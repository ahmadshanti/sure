# The accounts the user is asked about on the review page, from one
# assessment (Query).
#
# pending   accounts the assessment could not count for lack of an answer.
#           Blocking ones hold money today and keep the result from being
#           worked out; the others are worth nothing today and only keep it
#           partial (Zakat::Assessment). Blocking first, then by name.
# answered  the user's confirmed answers, so they can be changed later.
#
# Only accounts in the user's finances are listed.
class Zakat::Review
  # share_asked: the account is shared with the user, or the user owns it
  # and shares it with someone else, so their share may be below 100%.
  Row = Data.define(:account, :setting, :blocking, :share_asked)

  def initialize(result:, user:)
    @result = result
    @user = user
  end

  def pending
    @pending ||= pending_ids.filter_map { |id, blocking| (account = accounts[id]) && row(account, blocking) }
                            .sort_by { |row| [ row.blocking ? 0 : 1, row.account.name.downcase ] }
  end

  def pending?
    pending.any?
  end

  def answered
    @answered ||= accounts.values.reject { |account| pending_ids.key?(account.id) }
                          .filter_map { |account| (setting = saved[account.id]) && setting.confirmed? && row(account, false) }
                          .sort_by { |row| row.account.name.downcase }
  end

  private
    # account id => blocking, from the assessment's blockers.
    def pending_ids
      @pending_ids ||= @result.blockers.each_with_object({}) do |blocker, ids|
        next if blocker.account_id.nil?

        if blocker.kind == :needs_input
          ids[blocker.account_id] = true
        elsif blocker.kind == :unknown && blocker.rule == "needs_input"
          ids[blocker.account_id] ||= false
        end
      end
    end

    def accounts
      @accounts ||= @user.family.accounts.included_in_finances_for(@user)
                         .where(id: pending_ids.keys + saved_account_ids)
                         .includes(:accountable, :account_shares).index_by(&:id)
    end

    def saved_account_ids
      @saved_account_ids ||= Zakat::AccountSetting.where(user: @user).confirmed.pluck(:account_id)
    end

    def saved
      @saved ||= Zakat::AccountSetting.where(user: @user, account_id: accounts.keys).index_by(&:account_id)
    end

    def others_shares
      @others_shares ||= Zakat::AccountSetting.others_shares(accounts.keys, @user)
    end

    def row(account, blocking)
      setting = saved[account.id] || Zakat::AccountSetting.propose(account, @user, others_share: others_shares.fetch(account.id, 0))
      shared = !account.owned_by?(@user) || account.account_shares.any?
      Row.new(account: account, setting: setting, blocking: blocking, share_asked: shared)
    end
end
