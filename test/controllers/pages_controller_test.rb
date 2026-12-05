require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  test "home renders" do
    get root_path
    assert_response :success
    assert_select "h1", "Locus"
  end
end
