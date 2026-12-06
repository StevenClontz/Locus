# Magic-link tokenizer whose links work only once: the token is derived from
# the user's current_sign_in_at (Devise :trackable), which changes on every
# sign-in and so invalidates any link already used. Tokens also expire after
# Devise.passwordless_login_within. See User.generates_token_for.
class SingleUseTokenizer
  def self.encode(resource, *)
    resource.generate_token_for(:passwordless_login)
  end

  def self.decode(token, resource_class, *)
    resource = resource_class.find_by_token_for(:passwordless_login, token)
    raise Devise::Passwordless::ExpiredTokenError unless resource
    raise Devise::Passwordless::InvalidTokenError unless resource.is_a?(resource_class)
    [ resource, {} ]
  end
end
