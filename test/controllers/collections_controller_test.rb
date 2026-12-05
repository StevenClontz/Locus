require "test_helper"

class CollectionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @collection = collections(:research_papers)
  end

  test "index lists root collections" do
    get collections_url
    assert_response :success
    assert_select "h1", text: /Collections/
    assert_select "a[href=?]", new_collection_path, text: /New Collection/
    assert_select "a", text: /Back to/, count: 0
    assert_select "h3", text: /Research Papers/
    assert_select "h3", text: /Mathematics/, count: 0
  end

  test "show renders content, subcollections and page navbar" do
    get collection_url(@collection)
    assert_response :success
    assert_select "h1", text: /Research Papers/
    assert_select ".prose strong", "Research Papers"
    assert_select "h2", text: /Areas:/
    assert_select "nav[aria-label=Pages]" do
      assert_select "ul > li > a", text: "About Research Papers"
      assert_select "ul > li > a", text: "Call for Papers"
      assert_select "ul > li > a", text: "Reviewer Notes", count: 0
      assert_select "ul .navbarMenu", count: 0
      assert_select ".navbarMenu a", text: /Reviewer Notes/
      assert_select ".navbarMenu a", text: /Organizer Drafts/
    end
  end

  test "page navbar omits empty dropdowns" do
    get collection_url(collections(:conference_materials))
    assert_select "nav[aria-label=Pages]" do
      assert_select "ul > li > a", text: "About Conference Materials"
      assert_select ".navbarMenu", count: 0
    end
  end

  test "page navbar is hidden when a collection has no pages" do
    get collection_url(collections(:mathematics))
    assert_response :success
    assert_select "nav[aria-label=Pages]", count: 0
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
end
