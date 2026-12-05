# One lunar year of holding wealth at or above the nisab. A madhhab that gives
# new money its own year has one hawl per lot (lot_key); otherwise every hawl
# uses the "main" lot.
#
# On the due date the obligation is fixed once: amount_due, currency, the
# snapshot of every input and finalized_at. After that the row is read-only;
# changes to past data reach the user as ledger corrections, never as a
# silent rewrite (docs/zakat-architecture.md, C5 and C11).
class Zakat::Hawl < ApplicationRecord
  belongs_to :profile, class_name: "Zakat::Profile", inverse_of: :hawls
  belongs_to :continued_from, class_name: "Zakat::Hawl", optional: true
  has_many :ledger_entries, class_name: "Zakat::LedgerEntry", foreign_key: :hawl_id, inverse_of: :hawl, dependent: :destroy

  STATES = %w[running broken due finalized].freeze
  FROZEN_ATTRIBUTES = %w[amount_due currency snapshot checksum finalized_at madhhab policy_version started_on due_on lot_key].freeze

  validates :state, inclusion: { in: STATES }
  validates :madhhab, inclusion: { in: Zakat::MADHHABS }
  validates :lot_key, :policy_version, :started_on, :started_on_hijri, :due_on, presence: true
  validates :saved_amount, numericality: { greater_than_or_equal_to: 0 }
  validates :amount_due, :currency, :snapshot, :finalized_at, presence: true, if: :finalized?
  validate :frozen_after_finalization, on: :update

  before_validation :fill_dates, on: :create

  scope :finalized, -> { where(state: "finalized") }
  scope :unfinalized, -> { where(state: %w[running due]) }
  scope :oldest_due_first, -> { order(:due_on, :created_at) }

  STATES.each do |name|
    define_method("#{name}?") { state == name }
  end

  # Fixes the obligation on the due date. Called once, by FinalizeObligation.
  def finalize!(amount:, currency:, snapshot:)
    raise ArgumentError, "hawl #{id} is already finalized" if finalized?

    update!(state: "finalized", amount_due: amount, currency: currency, snapshot: snapshot,
            checksum: Digest::SHA256.hexdigest(snapshot.to_json), finalized_at: Time.current)
  end

  def accepted_entries
    ledger_entries.where.not(accepted_at: nil)
  end

  # remaining = due + accepted arrears - accepted overpayments and cancellations - payments
  def remaining
    return nil unless finalized?

    totals = accepted_entries.group(:kind).sum(Arel.sql("COALESCE(amount_in_hawl_currency, amount)"))
    value = amount_due + totals.fetch("arrears", 0) - totals.fetch("overpayment", 0) -
            totals.fetch("cancellation", 0) - totals.fetch("payment", 0)
    [ value, 0 ].max
  end

  def paid
    return 0 unless finalized?

    accepted_entries.where(kind: "payment").sum(Arel.sql("COALESCE(amount_in_hawl_currency, amount)"))
  end

  # What was still owed on a date: the same sum as #remaining, counting only
  # payments made before that date. A later hawl's base uses it, where the
  # madhhab reduces it by zakat still owed (arrears.prior_zakat_reduces_later_base).
  def remaining_on(date)
    return nil unless finalized?

    entries = accepted_entries.where.not(kind: "payment").or(accepted_entries.where(kind: "payment", paid_on: ...date))
    totals = entries.group(:kind).sum(Arel.sql("COALESCE(amount_in_hawl_currency, amount)"))
    value = amount_due + totals.fetch("arrears", 0) - totals.fetch("overpayment", 0) -
            totals.fetch("cancellation", 0) - totals.fetch("payment", 0)
    [ value, 0 ].max
  end

  private
    def fill_dates
      return if started_on.blank?

      self.started_on_hijri ||= Zakat::HijriDate.from_date(started_on).to_s
      self.due_on ||= Zakat::HijriDate.from_date(started_on).next_year.to_date
    end

    def frozen_after_finalization
      return unless state_was == "finalized"

      changed = changes.keys & (FROZEN_ATTRIBUTES + [ "state" ])
      errors.add(:base, "a finalized hawl is read-only; record a correction instead") if changed.any?
    end
end
