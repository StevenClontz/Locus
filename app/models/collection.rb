class Collection < ApplicationRecord
  IMAGE_CONTENT_TYPES = %w[image/png image/jpeg image/gif image/webp image/avif image/svg+xml].freeze
  MAX_IMAGE_SIZE = 10.megabytes

  has_ancestry
  has_many :pages, dependent: :destroy
  has_many :admins, dependent: :destroy
  has_many :direct_admin_users, through: :admins, source: :user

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
  validate :admin_emails_are_valid
  after_save :sync_admins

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
  # else the nearest ancestor's. Returns an attachment, or nil.
  def inherited_image(kind)
    attachment = public_send(kind)
    # Skip uploads that are marked for removal or not yet saved (e.g. one that
    # just failed validation).
    if attachment.attached? && attachment.blob.persisted? && !public_send("remove_#{kind}")
      return attachment
    end
    parent&.inherited_image(kind)
  end

  # Users who administer this collection directly or through an ancestor.
  def admin_users
    User.where(id: Admin.where(collection_id: path_ids).select(:user_id))
  end

  def has_admin?(user)
    return false if user.blank?
    Admin.exists?(collection_id: path_ids.compact, user_id: user.id)
  end

  # Comma-separated emails of this collection's direct admins (form field).
  # Saving adds and removes admins to match, creating accounts for new emails.
  def admin_emails
    @admin_emails || direct_admin_users.pluck(:email).sort.join(", ")
  end

  def admin_emails=(value)
    @admin_emails = value.to_s
  end

  # Emails of admins inherited from ancestors (shown as a hint in the form).
  def inherited_admin_emails
    User.where(id: Admin.where(collection_id: ancestor_ids).select(:user_id)).order(:email).pluck(:email)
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

    def parsed_admin_emails
      @admin_emails.to_s.split(/[\s,;]+/).map { |email| email.strip.downcase }.compact_blank.uniq
    end

    def admin_emails_are_valid
      return if @admin_emails.nil?
      parsed_admin_emails.reject { |email| email.match?(URI::MailTo::EMAIL_REGEXP) }.each do |email|
        errors.add(:admin_emails, "contains an invalid email: #{email}")
      end
    end

    def sync_admins
      return if @admin_emails.nil?
      users = parsed_admin_emails.map { |email| User.find_or_create_by!(email: email) }
      admins.where.not(user_id: users.map(&:id)).destroy_all
      users.each { |user| admins.find_or_create_by!(user: user) }
      @admin_emails = nil
    end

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
