# Authorization rules (cancancan).
#
# - Everyone can read collections and their public and unlisted pages.
# - Signed-in users can read and update their own account.
# - Collection admins manage their collections, every subcollection beneath
#   them, and all pages in those collections (including private ones). Only
#   site admins can create top-level collections.
# - Site admins manage everything.
class Ability
  include CanCan::Ability

  def initialize(user)
    can :read, Collection
    can :read, Page, visibility: %w[public unlisted]

    return if user.blank?

    can [ :read, :update ], User, id: user.id

    if user.site_admin?
      can :manage, :all
      return
    end

    # A new subcollection's path includes its parent, so admins of the parent
    # can create it; a new top-level collection has no admins.
    can :manage, Collection do |collection|
      collection.has_admin?(user)
    end
    can :manage, Page do |page|
      page.collection.present? && page.collection.has_admin?(user)
    end
  end
end
