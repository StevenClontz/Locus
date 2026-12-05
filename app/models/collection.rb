class Collection < ApplicationRecord
  has_ancestry
  has_many :pages, dependent: :destroy

  validates :title, presence: true
  validates :short_title, presence: true
  validates :time_zone, inclusion: { in: ->(_) { ActiveSupport::TimeZone.all.map(&:name) } }, allow_blank: true

  default_scope { order(:order, :title) }

  def inherited_time_zone
    return time_zone if time_zone.present?
    parent_time_zone
  end

  def parent_time_zone
    return "UTC" unless parent
    parent.inherited_time_zone
  end

  # What this collection is called by its parent (e.g. "Session").
  def collection_name
    return "Collection" unless parent
    parent.subcollection_name
  end

  def short_title_path
    return short_title unless parent
    "#{parent.short_title_path} / #{short_title}"
  end

  def public_pages
    pages.public_visibility
  end

  def unlisted_pages
    pages.unlisted_visibility
  end

  def private_pages
    pages.private_visibility
  end

  def non_public_pages
    pages.where.not(visibility: :public)
  end

  # Breadcrumbs from this collection down to other_collection.
  def relative_crumbs(other_collection, with_links = false)
    subpath = other_collection.path.filter do |c|
      c.ancestors.include?(self)
    end
    subpath.map do |c|
      { text: c.short_title, link: with_links ? c : nil }
    end
  end
end
