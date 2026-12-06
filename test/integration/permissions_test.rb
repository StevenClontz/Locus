require "test_helper"

class PermissionsTest < ActionDispatch::IntegrationTest
  setup do
    @root = collections(:research_papers)
    @child = collections(:mathematics)
    @other = collections(:conference_materials)
  end

  test "guests can read but are sent to sign in to change anything" do
    get collection_path(@root)
    assert_response :success
    assert_select "#collection-navbar label", text: /Unlisted|Private|Admin/, count: 0

    get page_path(pages(:reviewer_notes))
    assert_response :success

    get page_path(pages(:organizer_drafts))
    assert_redirected_to new_user_session_path

    get edit_collection_path(@root)
    assert_redirected_to new_user_session_path

    assert_no_difference("Collection.count") { post collections_path, params: { collection: { title: "X", short_title: "X" } } }
    assert_no_difference("Page.count") { delete page_path(pages(:about_research_papers)) }
  end

  test "a guest who signs in returns to the page they wanted" do
    get edit_collection_path(@root)
    sign_in users(:organizer)
    get new_user_session_path
    assert_redirected_to edit_collection_path(@root)
  end

  test "members can't see private pages or admin menus" do
    sign_in users(:member)
    get page_path(pages(:organizer_drafts))
    assert_redirected_to root_path
    assert_equal "You are not authorized to access this page.", flash[:alert]

    get collection_path(@root)
    assert_select "#collection-navbar label", text: /Unlisted|Private|Admin/, count: 0
  end

  test "collection admins manage their tree but nothing else" do
    sign_in users(:organizer)

    get collection_path(@root)
    assert_select "#collection-navbar label", text: /Private/
    assert_select "#collection-navbar .navbarMenu a[href=?]", edit_collection_path(@root)

    get collections_path
    assert_select "#collection-navbar a[href=?]", new_collection_path, count: 0
    assert_select "h3 svg title", text: "Icon: Key", count: 1

    patch collection_path(@child), params: { collection: { short_title: "M" } }
    assert_redirected_to collection_path(@child)

    post collections_path, params: { collection: { title: "Physics", short_title: "Phys", parent_id: @child.id } }
    assert_equal @child, Collection.find_by!(title: "Physics").parent

    post collection_pages_path(@child), params: { page: { title: "Schedule", visibility: "private" } }
    assert Page.exists?(title: "Schedule")

    assert_no_difference("Collection.count") { post collections_path, params: { collection: { title: "Root", short_title: "Root" } } }
    assert_redirected_to root_path

    patch collection_path(@other), params: { collection: { short_title: "Nope" } }
    assert_not_equal "Nope", @other.reload.short_title

    patch collection_path(@child), params: { collection: { parent_id: @other.id } }
    assert_equal @root, @child.reload.parent, "can't move a collection somewhere they don't manage"

    delete page_path(pages(:about_conference_materials))
    assert Page.exists?(pages(:about_conference_materials).id)
  end

  test "collection admins can name other admins" do
    sign_in users(:organizer)
    get edit_collection_path(@child)
    assert_select "p", text: /organizer@example.com/
    patch collection_path(@child), params: { collection: { admin_emails: "helper@example.com" } }
    assert @child.has_admin?(User.find_by!(email: "helper@example.com"))
  end

  test "site admins create root collections" do
    sign_in users(:site_admin)
    assert_difference("Collection.count") { post collections_path, params: { collection: { title: "Root", short_title: "Root" } } }
    patch collection_path(@child), params: { collection: { parent_id: @other.id } }
    assert_equal @other, @child.reload.parent
  end
end
