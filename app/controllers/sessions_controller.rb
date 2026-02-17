#app/controllers/sessions_controller.rb
class SessionsController < Devise::SessionsController
  layout 'single'
  before_action :setup_no_link
  before_action :check_register

  private

  def setup_no_link
    @disable_footer = true
  end
end
