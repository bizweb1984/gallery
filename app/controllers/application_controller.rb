class ApplicationController < ActionController::Base
  before_action do
    resource = controller_name.singularize.to_sym
    method = "#{resource}_params"
    params[resource] &&= send(method) if respond_to?(method, true)
  end
  before_action :configure_permitted_parameters, if: :devise_controller?

  # Prevent CSRF attacks by raising an exception.
  # For APIs, you may want to use :null_session instead.
  protect_from_forgery with: :exception

  rescue_from CanCan::AccessDenied do |exception|
    # redirect_to main_app.root_url, :notice => exception.message
    redirect_to main_app.root_url, notice: 'We are sorry but you do not have permission to do that'
  end

  def after_sign_in_path_for(resource)
    session[:previous_url] || home_index_url
  end

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.for(:sign_up) << :newsletter
  end

  def check_register
    @enable_register = if ActiveRecord::Base.connection.table_exists? 'global_settings'
                         GlobalSetting.find_by(name: 'register').value
                       else
                         true
                       end
  end
end
