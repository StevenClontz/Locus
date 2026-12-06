require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "an account can be created from just an email" do
    user = User.create!(email: "  New.Person@Example.com ")
    assert_equal "new.person@example.com", user.email
    assert_not user.profile_complete?
    assert_equal "new.person@example.com", user.full_name
  end

  test "the profile is required in the profile context" do
    user = User.new(email: "new@example.com")
    assert_not user.valid?(:profile)
    %i[first_name last_name affiliation position position_type].each do |attribute|
      assert_includes user.errors[attribute], "can't be blank"
    end
  end

  test "emails are unique ignoring case and must look like emails" do
    assert_not User.new(email: "MEMBER@example.com").valid?
    assert_not User.new(email: "not an email").valid?
  end

  test "rejects an unknown position type" do
    user = users(:member)
    user.position_type = "astronaut"
    assert_not user.valid?
  end

  test "names and descriptions" do
    user = users(:organizer)
    assert user.profile_complete?
    assert_equal "Olive Organizer", user.full_name
    assert_equal "Professor of Mathematics at Example University", user.description
    assert_includes User.position_type_options, [ "Graduate student", "grad_student" ]
  end

  test "sign-in tokens work once" do
    user = users(:member)
    token = SingleUseTokenizer.encode(user)
    assert_equal user, SingleUseTokenizer.decode(token, User).first

    user.update!(current_sign_in_at: Time.current)
    assert_raises(Devise::Passwordless::ExpiredTokenError) { SingleUseTokenizer.decode(token, User) }
  end

  test "sign-in tokens expire" do
    user = users(:member)
    token = SingleUseTokenizer.encode(user)
    travel 21.minutes do
      assert_raises(Devise::Passwordless::ExpiredTokenError) { SingleUseTokenizer.decode(token, User) }
    end
  end
end
