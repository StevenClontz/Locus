require "test_helper"

class AbilityTest < ActiveSupport::TestCase
  setup do
    @root = collections(:research_papers)
    @child = collections(:mathematics)
    @other = collections(:conference_materials)
  end

  test "guests read collections and public or unlisted pages only" do
    ability = Ability.new(nil)
    assert ability.can?(:read, @root)
    assert ability.can?(:read, pages(:about_research_papers))
    assert ability.can?(:read, pages(:reviewer_notes))
    assert ability.cannot?(:read, pages(:organizer_drafts))
    assert ability.cannot?(:update, @root)
    assert ability.cannot?(:update, pages(:about_research_papers))
    assert ability.cannot?(:create, Collection.new)
  end

  test "members manage only their own account" do
    member = users(:member)
    ability = Ability.new(member)
    assert ability.can?(:update, member)
    assert ability.cannot?(:update, users(:organizer))
    assert ability.cannot?(:read, pages(:organizer_drafts))
    assert ability.cannot?(:update, @root)
  end

  test "collection admins manage their collection, its subcollections and their pages" do
    ability = Ability.new(users(:organizer))
    assert ability.can?(:manage, @root)
    assert ability.can?(:destroy, @child)
    assert ability.can?(:create, Collection.new(parent: @root))
    assert ability.can?(:create, Collection.new(parent: @child))
    assert ability.can?(:read, pages(:organizer_drafts))
    assert ability.can?(:destroy, pages(:reviewer_notes))
    assert ability.can?(:create, @root.pages.new)

    assert ability.cannot?(:update, @other)
    assert ability.cannot?(:update, pages(:about_conference_materials))
    assert ability.cannot?(:create, Collection.new)
    assert ability.cannot?(:create, Collection.new(parent: @other))
    assert ability.cannot?(:update, users(:member))
  end

  test "site admins manage everything" do
    ability = Ability.new(users(:site_admin))
    assert ability.can?(:manage, :all)
    assert ability.can?(:create, Collection.new)
    assert ability.can?(:update, @other)
    assert ability.can?(:update, users(:member))
  end
end
