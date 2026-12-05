require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @page = pages(:about_research_papers)
    @collection = @page.collection
  end

  test "show renders markdown and highlights the page in the navbar" do
    get page_url(@page)
    assert_response :success
    assert_select ".prose", text: /provides information/
    assert_select "nav[aria-label=Pages] a[aria-current=page]", "About Research Papers"
  end

  test "show as json" do
    get page_url(@page, format: :json)
    assert_response :success
    assert_equal "About Research Papers", response.parsed_body["title"]
  end

  test "new" do
    get new_collection_page_url(@collection)
    assert_response :success
    assert_select "form[action=?]", collection_pages_path(@collection)
  end

  test "create" do
    assert_difference("@collection.pages.count") do
      post collection_pages_url(@collection), params: { page: { title: "Schedule", content: "# Day 1", visibility: "unlisted" } }
    end
    page = Page.find_by!(title: "Schedule")
    assert page.unlisted_visibility?
    assert_redirected_to page_url(page)
  end

  test "create with invalid params re-renders form" do
    post collection_pages_url(@collection), params: { page: { title: "" } }
    assert_response :unprocessable_entity
  end

  test "edit" do
    get edit_page_url(@page)
    assert_response :success
  end

  test "update" do
    patch page_url(@page), params: { page: { title: "About" } }
    assert_redirected_to page_url(@page)
    assert_equal "About", @page.reload.title
  end

  test "destroy" do
    assert_difference("Page.count", -1) { delete page_url(@page) }
    assert_redirected_to collection_url(@collection)
  end
end
