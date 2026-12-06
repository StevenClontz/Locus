# Sign-in: emails a single-use sign-in link. An unknown email is sent to
# sign-up with the address filled in.
class Users::SessionsController < Devise::Passwordless::SessionsController
  def create
    email = create_params[:email].to_s.strip.downcase
    return super if email.blank? || resource_class.find_for_authentication(email: email)

    redirect_to new_user_registration_path(email: email),
      notice: "There's no account for #{email} yet. Fill in your profile to create one."
  end

  protected

    # Stay on the sign-in page, so a mistyped address can be fixed.
    def after_magic_link_sent_path_for(_resource)
      new_user_session_path
    end
end
