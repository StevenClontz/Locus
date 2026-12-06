require "test_helper"

class CollectionTest < ActiveSupport::TestCase
  setup do
    @root = collections(:research_papers)
    @child = collections(:mathematics)
  end

  test "requires title and short title" do
    collection = Collection.new
    assert_not collection.valid?
    assert_includes collection.errors[:title], "can't be blank"
    assert_includes collection.errors[:short_title], "can't be blank"
  end

  test "time zone must be a Rails time zone name" do
    @root.time_zone = "America/Chicago"
    assert_not @root.valid?
    @root.time_zone = "Central Time (US & Canada)"
    assert @root.valid?
  end

  test "forms a tree" do
    assert_equal @root, @child.parent
    assert_includes @root.children, @child
    assert_equal [ @root, collections(:conference_materials) ], Collection.roots.to_a
  end

  test "collection_name uses the parent's subcollection name" do
    assert_equal "Collection", @root.collection_name
    assert_equal "Area", @child.collection_name
  end

  test "short_title_path joins ancestors" do
    assert_equal "Papers / Math", @child.short_title_path
  end

  test "inherited falls back to ancestors" do
    assert_equal "https://example.com/banner.jpg", @child.inherited(:banner_url)
    assert_nil @child.inherited(:icon_url)
  end

  test "time zone is inherited, defaulting to UTC" do
    assert_equal "Central Time (US & Canada)", @child.inherited_time_zone
    assert_equal "UTC", collections(:conference_materials).inherited_time_zone
  end

  test "pages are grouped by visibility" do
    assert_equal [ pages(:about_research_papers), pages(:call_for_papers) ], @root.public_pages.to_a
    assert_equal [ pages(:reviewer_notes) ], @root.unlisted_pages.to_a
    assert_equal [ pages(:organizer_drafts) ], @root.private_pages.to_a
    assert_equal 2, @root.non_public_pages.count
  end

  test "renders markdown content" do
    assert_includes @root.to_html(:content), "<strong>Research Papers</strong>"
  end

  test "destroying a collection destroys its pages" do
    assert_difference("Page.count", -1) { collections(:conference_materials).destroy }
  end
end
