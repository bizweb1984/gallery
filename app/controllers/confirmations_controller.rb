class ConfirmationsController < Devise::ConfirmationsController
  layout 'single'
  before_action :check_register
  before_action :setup_no_link

  def show
    self.resource = resource_class.confirm_by_token(params[:confirmation_token])
    yield resource if block_given?

    if resource.errors.empty?
      set_flash_message(:notice, :confirmed) if is_flashing_format?
      sign_in(resource) # <= THIS LINE ADDED
      respond_with_navigational(resource){ redirect_to after_sign_in_path_for(resource) }
    else
      respond_with_navigational(resource.errors, :status => :unprocessable_entity){ render :new }
    end
  end

  private

  def setup_no_link
    @disable_footer = true
  end
end