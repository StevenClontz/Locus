require "test_helper"

class AuthenticationTest < ActionDispatch::IntegrationTest
  setup { ActionMailer::Base.deliveries.clear }

  def sign_in_link_from_last_email
    mail = ActionMailer::Base.deliveries.last
    assert mail.multipart?, "expected HTML and text parts"
    URI(mail.text_part.body.to_s[%r{https?://\S+}]).request_uri
  end

  test "signing in by emailed link" do
    member = users(:member)
    post user_session_path, params: { user: { email: " Member@Example.com " } }
    assert_redirected_to new_user_session_path
    mail = ActionMailer::Base.deliveries.last
    assert_equal [ member.email ], mail.to
    assert_equal "Your Locus sign-in link", mail.subject
    assert_includes mail.html_part.body.to_s, "Sign in to Locus"
    assert_includes mail.html_part.body.to_s, "#fff6dc", "uses the branded mailer layout"

    link = sign_in_link_from_last_email
    head link
    assert_response :ok, "a HEAD request (mail link scanners) must not use the link"

    get link
    assert_redirected_to root_path
    follow_redirect!
    assert_select "header", text: /Max Member/

    delete destroy_user_session_path
    get link
    assert_response :unprocessable_entity, "links work only once"
    assert_select "p", text: /Invalid or expired login link/
    assert_select "header", text: /Max Member/, count: 0
  end

  test "an unknown email is sent to sign-up with the email filled in" do
    post user_session_path, params: { user: { email: "stranger@example.com" } }
    assert_redirected_to new_user_registration_path(email: "stranger@example.com")
    assert_empty ActionMailer::Base.deliveries
    follow_redirect!
    assert_select "input[name='user[email]'][value=?]", "stranger@example.com"
  end

  test "sign-up requires a profile and emails a sign-in link" do
    assert_no_difference("User.count") do
      post user_registration_path, params: { user: { email: "new@example.com", first_name: "New" } }
    end
    assert_response :unprocessable_entity
    assert_select "li", text: /Affiliation can't be blank/

    assert_difference("User.count") do
      post user_registration_path, params: { user: {
        email: "new@example.com", first_name: "New", last_name: "Person", affiliation: "Somewhere",
        position: "Student", position_type: "undergrad_student", site_admin: "1"
      } }
    end
    assert_redirected_to new_user_session_path
    user = User.find_by!(email: "new@example.com")
    assert_not user.site_admin?
    assert_equal [ user.email ], ActionMailer::Base.deliveries.last.to

    get sign_in_link_from_last_email
    follow_redirect!
    assert_select "header", text: /New Person/
  end

  test "a signed-in user with an incomplete profile must finish it first" do
    user = User.create!(email: "admin-only@example.com")
    sign_in user
    get collections_path
    assert_redirected_to edit_user_registration_path
    follow_redirect!
    assert_select "p", text: /complete your profile/

    put user_registration_path, params: { user: {
      first_name: "Ann", last_name: "Only", affiliation: "Somewhere", position: "Lecturer",
      position_type: "faculty", email: "changed@example.com"
    } }
    assert_redirected_to collections_path, "returns to where they were going"
    assert user.reload.profile_complete?
    assert_equal "admin-only@example.com", user.email

    put user_registration_path, params: { user: { first_name: "Anne" } }
    assert_redirected_to edit_user_registration_path
  end

  test "the header offers sign in to guests and a menu to users" do
    get root_path
    assert_select "header a[href=?]", new_user_session_path, text: /Sign in/

    sign_in users(:site_admin)
    get root_path
    assert_select "header", text: /Site admin/
    assert_select "header .navbarMenu a[href=?][data-turbo-method=delete]", destroy_user_session_path
    assert_select "header .navbarMenu a[href=?]", edit_user_registration_path
  end
end
