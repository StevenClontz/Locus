require "test_helper"

class CollectionTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper
  include ActionDispatch::TestProcess::FixtureFile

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

  test "accepts an uploaded icon and banner" do
    @root.icon = fixture_file_upload("icon.png", "image/png")
    @root.banner = fixture_file_upload("icon.png", "image/png")
    assert @root.valid?
    assert @root.icon.variable?
  end

  test "resizes uploaded images" do
    @root.update!(icon: fixture_file_upload("icon.png", "image/png"),
                  banner: fixture_file_upload("icon.png", "image/png"))
    icon = @root.icon.variant(:display).processed
    assert_equal [ 400, 400 ], icon.image.blob.then { |b| b.analyze; [ b.metadata[:width], b.metadata[:height] ] }
    assert @root.banner.variant(:display).processed.image.attached?
  end

  test "rejects non-image uploads" do
    @root.icon = fixture_file_upload("notes.txt", "text/plain")
    assert_not @root.valid?
    assert_includes @root.errors[:icon].first, "must be a PNG"
  end

  test "rejects oversized uploads" do
    @root.banner = fixture_file_upload("icon.png", "image/png")
    @root.banner.blob.byte_size = Collection::MAX_IMAGE_SIZE + 1
    assert_not @root.valid?
    assert_includes @root.errors[:banner].first, "smaller than"
  end

  test "inherited_image prefers an upload, then a URL, then ancestors" do
    assert_equal "https://example.com/banner.jpg", @child.inherited_image(:banner)
    assert_nil @child.inherited_image(:icon)

    @root.update!(icon: fixture_file_upload("icon.png", "image/png"))
    assert_equal @root.icon.blob, @child.reload.inherited_image(:icon).blob

    @child.update!(icon_url: "https://example.com/child.png")
    assert_equal "https://example.com/child.png", @child.inherited_image(:icon)

    @child.update!(icon: fixture_file_upload("icon.png", "image/png"))
    assert_equal @child.icon.blob, @child.inherited_image(:icon).blob
  end

  test "remove_icon purges the uploaded icon" do
    @root.update!(icon: fixture_file_upload("icon.png", "image/png"))
    perform_enqueued_jobs do
      @root.update!(remove_icon: true)
    end
    assert_not @root.reload.icon.attached?
  end

  test "remove_icon is ignored when a new icon is uploaded at the same time" do
    @root.update!(icon: fixture_file_upload("icon.png", "image/png"))
    perform_enqueued_jobs do
      @root.update!(remove_icon: true, icon: fixture_file_upload("icon.png", "image/png"))
    end
    assert @root.reload.icon.attached?
  end
end
