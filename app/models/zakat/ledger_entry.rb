# An append-only record against a hawl's obligation:
#
# - payment: money the user paid toward a finalized hawl (accepted at once)
# - advance: money paid before any hawl was due; it has no hawl yet and is
#   applied when the next hawl is finalized
# - arrears / overpayment: a correction proposed when back-dated data changes a
#   finalized hawl; it only counts once the user accepts it
# - cancellation: the user declares the wealth was lost after the due date
#   without negligence (Maliki and others); it also needs acceptance
#
# Rows are never edited. The only allowed change is the user's answer to a
# proposed correction: accepted (it counts) or rejected (it never counts, and
# the same recomputed figure is not proposed again).
class Zakat::LedgerEntry < ApplicationRecord
  belongs_to :user
  belongs_to :hawl, class_name: "Zakat::Hawl", optional: true, inverse_of: :ledger_entries
  belongs_to :entry, optional: true

  KINDS = %w[payment advance arrears overpayment cancellation].freeze
  CORRECTIONS = %w[arrears overpayment cancellation].freeze

  validates :kind, inclusion: { in: KINDS }
  validates :amount, numericality: { greater_than: 0 }
  validates :currency, :paid_on, :group_key, :idempotency_key, presence: true
  validates :hawl, presence: true, unless: :advance?
  validates :reason, presence: true, if: :correction?
  validate :hawl_is_finalized, on: :create, unless: :advance?
  validate :only_acceptance_changes, on: :update
  validate :accepted_or_rejected_once, on: :update

  before_validation :default_group_key, on: :create

  scope :accepted, -> { where.not(accepted_at: nil) }
  scope :pending, -> { where(accepted_at: nil, rejected_at: nil) }

  # The idempotency key of the payment rows that apply an advance to a hawl.
  def self.application_key(advance)
    "advance:#{advance.id}"
  end

  def advance?
    kind == "advance"
  end

  def correction?
    CORRECTIONS.include?(kind)
  end

  def accept!
    update!(accepted_at: Time.current)
  end

  def reject!
    update!(rejected_at: Time.current)
  end

  def rejected?
    rejected_at.present?
  end

  def pending?
    accepted_at.nil? && rejected_at.nil?
  end

  private
    def default_group_key
      self.group_key ||= SecureRandom.uuid
    end

    def hawl_is_finalized
      return if hawl.nil? || hawl.finalized?

      errors.add(:hawl, "must be finalized before payments or corrections are recorded")
    end

    def only_acceptance_changes
      return if (changes.keys - %w[accepted_at rejected_at updated_at]).empty?

      errors.add(:base, "ledger entries are append-only")
    end

    def accepted_or_rejected_once
      return unless accepted_at_was.present? || rejected_at_was.present?
      return unless accepted_at_changed? || rejected_at_changed?

      errors.add(:base, "a correction is accepted or rejected once")
    end
end
