# Saves the user's answers about several accounts at once (Command): what
# the money in each is for. The user's share of an account is never asked;
# it comes from who holds the account (Zakat::AccountSetting#share_fraction).
#
# All or nothing: one invalid row saves no row. A row naming an account
# outside the user's finances saves nothing (:unknown_account), the same
# answer for another family's account as for one no longer shared.
#
# An answer only changes the user's own setting, so anyone the account is
# shared with, view-only included, may state its category for their own zakat.
#
# An unchanged, already confirmed setting is not touched. Otherwise a stated
# category marks the answer as the user's, and the setting is confirmed when
# a category was stated or its category does not depend on intent.
class Zakat::AnswerAccounts
  Result = Data.define(:status, :saved, :errors)

  def self.call(...)
    new(...).call
  end

  def initialize(user:, rows:)
    @user = user
    @rows = rows.map { |row| row.to_h.symbolize_keys }
  end

  def call
    accounts = @user.family.accounts.included_in_finances_for(@user).where(id: account_ids).index_by(&:id)
    return Result.new(status: :unknown_account, saved: [], errors: {}) unless accounts.size == account_ids.size

    saved = []
    errors = {}
    ActiveRecord::Base.transaction do
      @rows.each do |row|
        account = accounts.fetch(row[:account_id].to_s)
        setting = answer(account, row)
        next if setting.nil?

        if setting.save
          saved << setting
        else
          errors[setting.account_id] = setting.errors.full_messages
        end
      end
      raise ActiveRecord::Rollback if errors.any?
    end

    errors.any? ? Result.new(status: :invalid, saved: [], errors: errors) : Result.new(status: :saved, saved: saved, errors: {})
  end

  private
    def account_ids
      @account_ids ||= @rows.map { |row| row[:account_id].to_s }.uniq
    end

    # The setting to save for the row, or nil when there is nothing to save.
    def answer(account, row)
      setting = Zakat::AccountSetting.for(account, @user)
      category_stated = row[:category].present?
      setting.category = row[:category] if category_stated
      return nil if setting.confirmed? && !setting.changed?

      setting.source = "user" if category_stated
      setting.confirmed_at = Time.current if category_stated || !Zakat::AccountSetting::INTENT_DEPENDENT.include?(setting.category)
      setting
    end
end
