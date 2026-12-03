class ApplicationController < ActionController::Base
  before_action :configure_permitted_parameters, if: :devise_controller?

  helper_method :current_cart

  private

  def current_cart
    @current_cart ||= Cart.new(session)
  end

  # Let Devise accept our extra account fields (feature 3.1.5).
  def configure_permitted_parameters
    extra_fields = %i[username street_address city postal_code province_id]
    devise_parameter_sanitizer.permit(:sign_up, keys: extra_fields)
    devise_parameter_sanitizer.permit(:account_update, keys: extra_fields)
  end
end
