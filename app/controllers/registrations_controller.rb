class RegistrationsController < Devise::RegistrationsController
  layout 'single'
  before_action :check_register
  before_action :redirect_to_home_home
  before_action :setup_no_link

  private
  def redirect_to_home_home
    redirect_to home_home_url unless @enable_register
  end

  def setup_no_link
    @disable_footer = true
  end
end