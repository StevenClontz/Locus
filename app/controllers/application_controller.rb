class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  before_action :require_complete_profile, unless: :devise_controller?

  rescue_from CanCan::AccessDenied, with: :access_denied

  private

    # Accounts created from just an email (e.g. new collection admins) fill in
    # their profile on first sign-in.
    def require_complete_profile
      return unless user_signed_in? && !current_user.profile_complete?

      store_location_for(:user, request.fullpath) if storable_request?
      redirect_to edit_user_registration_path, notice: "Please complete your profile to continue."
    end

    def access_denied(exception)
      if user_signed_in?
        redirect_back_or_to root_path, alert: exception.message
      else
        store_location_for(:user, request.fullpath) if storable_request?
        redirect_to new_user_session_path, alert: "Please sign in to continue."
      end
    end

    # Only page views are worth returning to after signing in.
    def storable_request?
      request.get? || request.head?
    end
end
