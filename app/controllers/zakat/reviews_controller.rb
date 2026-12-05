# The account review: every account the user still has to answer about, with
# Sure's proposal filled in, saved in one go (Zakat::AnswerAccounts), plus the
# answers already given, so they can be changed. Only amounts-free answers
# are accepted: a category and the user's share.
class Zakat::ReviewsController < ApplicationController
  before_action :require_enrolment

  def show
    @review = build_review
    redirect_to zakat_path if @review.pending.empty? && @review.answered.empty?
  end

  def update
    result = Zakat::AnswerAccounts.call(user: Current.user, rows: rows_params)

    case result.status
    when :saved
      Zakat::RecalculateJob.perform_later(Current.user) if result.saved.any?
      redirect_to zakat_path, notice: t(".success")
    when :unknown_account
      redirect_to zakat_review_path, alert: t(".unavailable")
    else
      @review = build_review
      @errors = result.errors
      @submitted = rows_params.index_by { |row| row[:account_id] }
      flash.now[:alert] = t(".invalid")
      render :show, status: :unprocessable_entity
    end
  end

  private
    def require_enrolment
      redirect_to zakat_path unless Zakat::Profile.find_by(user: Current.user)&.enrolled?
    end

    def build_review
      @breadcrumbs = [ [ t("breadcrumbs.home"), root_path ], [ t("zakat.show.title"), zakat_path ], [ t("zakat.review.title"), nil ] ]
      Zakat::Review.new(result: Zakat::Assessment.call(user: Current.user), user: Current.user)
    end

    def rows_params
      @rows_params ||= params.fetch(:zakat_review, {}).permit(rows: %i[account_id category share_percent])
                             .fetch(:rows, []).map { |row| row.to_h.symbolize_keys }
    end
end
