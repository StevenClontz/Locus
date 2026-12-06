class Collection < ApplicationRecord
  IMAGE_CONTENT_TYPES = %w[image/png image/jpeg image/gif image/webp image/avif image/svg+xml].freeze
  MAX_IMAGE_SIZE = 10.megabytes

  has_ancestry
  has_many :pages, dependent: :destroy

  has_one_attached :icon do |attachable|
    attachable.variant :display, resize_to_fill: [ 400, 400 ]
  end
  has_one_attached :banner do |attachable|
    attachable.variant :display, resize_to_limit: [ 2400, 2400 ]
  end

  # Form checkboxes for deleting an uploaded icon or banner.
  attribute :remove_icon, :boolean, default: false
  attribute :remove_banner, :boolean, default: false
  before_save :remove_images

  validates :title, presence: true
  validates :short_title, presence: true
  validates :time_zone, inclusion: { in: ->(_) { ActiveSupport::TimeZone.all.map(&:name) } }, allow_blank: true
  validate :images_are_valid

  default_scope { order(:order, :title) }

  def inherited_time_zone
    return time_zone if time_zone.present?
    parent_time_zone
  end

  def parent_time_zone
    return "UTC" unless parent
    parent.inherited_time_zone
  end

  # The icon or banner to show (:icon or :banner): this collection's upload,
  # else its URL, else the nearest ancestor's. Returns an attachment, a URL
  # string, or nil.
  def inherited_image(kind)
    attachment = public_send(kind)
    # Skip uploads that are marked for removal or not yet saved (e.g. one that
    # just failed validation).
    if attachment.attached? && attachment.blob.persisted? && !public_send("remove_#{kind}")
      return attachment
    end
    public_send("#{kind}_url").presence || parent&.inherited_image(kind)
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

  private

    def images_are_valid
      %i[icon banner].each do |kind|
        attachment = public_send(kind)
        next unless attachment.attached? && attachment_changes[kind.to_s].present?
        unless attachment.blob.content_type.in?(IMAGE_CONTENT_TYPES)
          errors.add(kind, "must be a PNG, JPEG, GIF, WebP, AVIF or SVG image")
        end
        if attachment.blob.byte_size > MAX_IMAGE_SIZE
          errors.add(kind, "must be smaller than #{MAX_IMAGE_SIZE / 1.megabyte} MB")
        end
      end
    end

    def remove_images
      %i[icon banner].each do |kind|
        next unless public_send("remove_#{kind}") && attachment_changes[kind.to_s].blank?
        public_send(kind).purge_later
      end
    end
end
