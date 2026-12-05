# Saves the user's answers about several accounts at once (Command): what
# the money in each is for, and the user's share of it.
#
# All or nothing: one invalid row saves no row. A row naming an account
# outside the user's finances saves nothing (:unknown_account), the same
# answer for another family's account as for one no longer shared.
#
# A row for an account the user does not own, with no share stated yet and
# a blank share, is left for later rather than refused, unless the user
# changed its category: that is an error, so the choice is not lost. An answer only
# changes the user's own setting, so anyone the account is shared with,
# view-only included, may state its category for their own zakat.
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
      lock_shares
      @rows.each do |row|
        account = accounts.fetch(row[:account_id].to_s)
        if share_missing?(account, row)
          errors[account.id] = [ I18n.t("zakat.answer_accounts.share_missing") ]
          next
        end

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

    # Shares of one account are checked against each other's saved rows, so
    # two users answering the same account wait for each other.
    def lock_shares
      account_ids.sort.each do |id|
        key = Digest::MD5.hexdigest("zakat:share:#{id}").to_i(16) % (2**62)
        ActiveRecord::Base.connection.execute(ActiveRecord::Base.sanitize_sql_array([ "SELECT pg_advisory_xact_lock(?)", key ]))
      end
    end

    # A changed category on an account whose share is not stated yet: saving
    # nothing would silently drop the user's choice.
    def share_missing?(account, row)
      setting = Zakat::AccountSetting.for(account, @user)
      setting.share_percent.nil? && row[:share_percent].blank? && row[:category].present? && row[:category] != setting.category
    end

    # The setting to save for the row, or nil when there is nothing to save.
    def answer(account, row)
      setting = Zakat::AccountSetting.for(account, @user)
      return nil if setting.share_percent.nil? && row[:share_percent].blank?

      category_stated = row[:category].present?
      setting.category = row[:category] if category_stated
      setting.share_percent = row[:share_percent] if row[:share_percent].present?
      return nil if setting.confirmed? && !setting.changed?

      setting.source = "user" if category_stated
      setting.confirmed_at = Time.current if category_stated || !Zakat::AccountSetting::INTENT_DEPENDENT.include?(setting.category)
      setting
    end
end
