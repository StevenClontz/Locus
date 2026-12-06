require "test_helper"

class CollectionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @collection = collections(:research_papers)
  end

  test "index lists root collections" do
    get collections_url
    assert_response :success
    assert_select "h1", text: /Collections/
    assert_select "#collection-navbar .navbarMenu a[href=?]", new_collection_path, text: /New Collection/
    assert_select "a", text: /Back to/, count: 0
    assert_select "h3", text: /Research Papers/
    assert_select "h3", text: /Mathematics/, count: 0
  end

  test "show renders content, subcollections and navbar" do
    get collection_url(@collection)
    assert_response :success
    assert_select "h1", text: /Research Papers/
    assert_select "h1 label", count: 0
    assert_select ".prose strong", "Research Papers"
    assert_select "h2", text: /Areas:/
    assert_select "#collection-navbar" do
      assert_select "ul > li > a", text: "About Research Papers"
      assert_select "ul > li > a", text: "Call for Papers"
      assert_select "ul > li > a", text: "Reviewer Notes", count: 0
      assert_select "ul .navbarMenu", count: 0
      assert_select "label", text: /Unlisted/
      assert_select ".navbarMenu a", text: /Reviewer Notes/
      assert_select ".navbarMenu a", text: /Organizer Drafts/
      assert_select ".navbarMenu a[href=?]", collection_path(collections(:mathematics)), text: /Math/
      assert_select ".navbarMenu a[href=?]", edit_collection_path(@collection), text: /Edit/
      assert_equal %w[Unlisted Private Areas Admin], css_select("label .select-none > span").map(&:text)
    end
  end

  test "navbar omits empty dropdowns" do
    get collection_url(collections(:conference_materials))
    assert_select "#collection-navbar" do
      assert_select "ul > li > a", text: "About Conference Materials"
      assert_select "label", text: /Unlisted|Private|Subcollections/, count: 0
      assert_select "label", text: /Admin/
    end
  end

  test "navbar has no page links when a collection has no pages" do
    get collection_url(collections(:mathematics))
    assert_response :success
    assert_select "#collection-navbar ul > li", count: 0
  end

  test "new" do
    get new_collection_url
    assert_response :success
    assert_select "form[action=?]", collections_path
  end

  test "new subcollection" do
    get new_subcollection_url(@collection)
    assert_response :success
    assert_select "input[name='collection[parent_id]'][value=?]", @collection.id
  end

  test "create collection" do
    assert_difference("Collection.count") do
      post collections_url, params: { collection: { title: "Seminar", short_title: "Sem" } }
    end
    assert_redirected_to collection_url(Collection.find_by!(title: "Seminar"))
  end

  test "create subcollection" do
    post collections_url, params: { collection: { title: "Physics", short_title: "Phys", parent_id: @collection.id } }
    assert_equal @collection, Collection.find_by!(title: "Physics").parent
  end

  test "create with invalid params re-renders form" do
    assert_no_difference("Collection.count") do
      post collections_url, params: { collection: { title: "" } }
    end
    assert_response :unprocessable_entity
  end

  test "edit" do
    get edit_collection_url(@collection)
    assert_response :success
  end

  test "update" do
    patch collection_url(@collection), params: { collection: { short_title: "RP", theme_color: "#ff0000", set_theme_color: "1" } }
    assert_redirected_to collection_url(@collection)
    assert_equal "RP", @collection.reload.short_title
    assert_equal "#ff0000", @collection.theme_color
  end

  test "update clears theme color when unchecked" do
    @collection.update!(theme_color: "#ff0000")
    patch collection_url(@collection), params: { collection: { theme_color: "#00ff00", set_theme_color: "0" } }
    assert_nil @collection.reload.theme_color
  end

  test "destroy returns to parent" do
    child = collections(:mathematics)
    assert_difference("Collection.count", -1) { delete collection_url(child) }
    assert_redirected_to collection_url(@collection)
  end

  test "uploads an icon and banner and shows them in the layout" do
    patch collection_url(@collection), params: { collection: {
      icon: fixture_file_upload("icon.png", "image/png"),
      banner: fixture_file_upload("icon.png", "image/png")
    } }
    assert_redirected_to collection_url(@collection)
    @collection.reload
    assert @collection.icon.attached?
    assert @collection.banner.attached?

    get collection_url(collections(:mathematics))
    assert_select "img[src*='/rails/active_storage/representations/']"
    assert_select "div[style*='/rails/active_storage/representations/']"
  end

  test "rejects a non-image icon" do
    patch collection_url(@collection), params: { collection: { icon: fixture_file_upload("notes.txt", "text/plain") } }
    assert_response :unprocessable_entity
    assert_select "li", text: /Icon must be a PNG/
  end

  test "edit form offers upload, removal and URL fields" do
    @collection.update!(icon: fixture_file_upload("icon.png", "image/png"))
    get edit_collection_url(@collection)
    assert_select "form[enctype='multipart/form-data']"
    assert_select "input[type=file][name='collection[icon]']"
    assert_select "input[type=file][name='collection[banner]']"
    assert_select "input[type=checkbox][name='collection[remove_icon]']"
    assert_select "input[type=checkbox][name='collection[remove_banner]']", count: 0
    assert_select "input[name='collection[banner_url]']"
  end

  test "banner URL is escaped inside the inline style" do
    @collection.update!(banner_url: "https://example.com/a');background:red;('")
    get collection_url(@collection)
    style = css_select("div[style*='background-image']").first["style"]
    assert_includes style, %(url("https://example.com/a');background:red;('"))
  end
end
