# frozen_string_literal: true

class ApplicationController < ActionController::Base
  before_action :authenticate_user! # Ensures the user is authenticated
  before_action :authenticate_admin!, only: [:admin_home, :manage_listings, :create_product]

  # Redirect if the current user is not an admin
  def authenticate_admin!
    unless current_user&.admin?
      redirect_to root_path, alert: 'You are not authorized to access this page.'
    end
  end

    protect_from_forgery with: :exception

  # Check if a user is logged in before executing any actions in derived controllers.
  # Note: You can skip this callback in controllers/actions where you don't need a user to be authenticated.

  # Set up strong parameters for Devise to handle additional user fields if any.
  before_action :configure_permitted_parameters, if: :devise_controller?

  protected

  # This method customizes the redirect path after signing in, directing admins and regular users to different paths.
  def after_sign_in_path_for(resource)
    if resource.admin?
      admin_home_path # This should be a path that you define in your routes.rb for the admin dashboard
    else
      root_path # Non-admin users are redirected to the root path, modify as necessary
    end
  end

  # Method to permit additional parameters through Devise (if needed, e.g., for sign up or account update).
  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:username, :admin])
    devise_parameter_sanitizer.permit(:account_update, keys: [:username, :admin])
  end

  # Add any other methods needed across controllers here
  # Example: Overriding the default behavior to handle RecordNotFound exceptions
  rescue_from ActiveRecord::RecordNotFound do |exception|
    respond_to do |format|
      format.html { redirect_to root_path, alert: 'Resource not found.' }
      format.json { render json: { error: 'Resource not found' }, status: :not_found }
    end
  end

end
