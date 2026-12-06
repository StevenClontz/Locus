# Sign-up and profile editing, without passwords. Signing up creates the
# account and emails a sign-in link (so the address is verified) rather than
# signing the person in.
class Users::RegistrationsController < Devise::RegistrationsController
  before_action :configure_permitted_parameters

  def new
    build_resource(email: params[:email])
    respond_with resource
  end

  def create
    build_resource(sign_up_params)

    if resource.save(context: :profile)
      resource.send_magic_link
      redirect_to new_user_session_path, status: :see_other,
        notice: "Account created. We've emailed a sign-in link to #{resource.email}."
    else
      clean_up_passwords resource
      respond_with resource
    end
  end

  protected

    def update_resource(resource, params)
      resource.assign_attributes(params)
      resource.save(context: :profile)
    end

    # Back to where they were going, if they were sent here to finish their profile.
    def after_update_path_for(resource)
      stored_location_for(resource) || edit_user_registration_path
    end

    def configure_permitted_parameters
      devise_parameter_sanitizer.permit(:sign_up, keys: [ :email, *User::PROFILE_ATTRIBUTES ])
      devise_parameter_sanitizer.permit(:account_update, keys: User::PROFILE_ATTRIBUTES, except: [ :email ])
    end
end
