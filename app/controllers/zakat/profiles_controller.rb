class Zakat::ProfilesController < ApplicationController
  before_action :set_profile

  def edit
  end

  def update
    if @profile.update(profile_params)
      redirect_to zakat_path, notice: t(".success")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private
    def set_profile
      @profile = Zakat::Profile.for(Current.user)
      @breadcrumbs = [ [ t("breadcrumbs.home"), root_path ], [ t("zakat.show.title"), zakat_path ], [ t("zakat.profiles.edit.title"), nil ] ]
    end

    def profile_params
      params.require(:zakat_profile).permit(:nisab_standard, :hawl_method, :calendar, :gold_price_per_gram, :silver_price_per_gram)
    end
end
