require "test_helper"

class PageTest < ActiveSupport::TestCase
  test "defaults to public with placeholder content" do
    page = collections(:research_papers).pages.create!(title: "New")
    assert page.public_visibility?
    assert_equal "Page content goes here.", page.content
  end

  test "requires a collection" do
    assert_not Page.new(title: "Orphan").valid?
  end

  test "is ordered by order then title" do
    assert_equal "About Research Papers", collections(:research_papers).pages.first.title
  end
end
