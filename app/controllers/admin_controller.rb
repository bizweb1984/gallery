class AdminController < ApplicationController
  layout 'admin'
  before_action :authenticate_user!
  before_action :verify_admin

  rescue_from CanCan::AccessDenied do |_exception|
    if current_user.is_bibliography_editor?
      flash[:error] = 'We are sorry but you only have permission to access Editor page'
      redirect_to editor_admin_bibliographies_url
    else
      flash[:error] = 'We are sorry but you do not have permission to do that'
      redirect_to admin_root_url
    end
  end

  def index; end

  private

  def verify_admin
    if current_user.is_visitor?
      flash[:error] = 'We are sorry but you do not have permission to do that'
      redirect_to home_index_url
    end
  end
end
