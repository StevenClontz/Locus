require "test_helper"

class LandingControllerTest < ActionDispatch::IntegrationTest
  test "index renders" do
    get root_path
    assert_response :success
    assert_select "h1", "Locus"
  end
end
