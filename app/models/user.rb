class User < ApplicationRecord
  devise :magic_link_authenticatable, :registerable, :rememberable, :trackable

  # Sign-in links are single-use: they embed current_sign_in_at, which changes
  # on each sign-in (see lib/single_use_tokenizer.rb).
  generates_token_for :passwordless_login, expires_in: Devise.passwordless_login_within do
    current_sign_in_at
  end

  enum :position_type, {
    faculty: 0,
    postdoc: 5,
    grad_student: 1,
    undergrad_student: 2,
    secondary_student: 3,
    staff: 6,
    other: 4
  }, validate: { allow_nil: true }

  POSITION_TYPE_LABELS = {
    "faculty" => "Faculty",
    "postdoc" => "Postdoctoral researcher",
    "grad_student" => "Graduate student",
    "undergrad_student" => "Undergraduate student",
    "secondary_student" => "Secondary school student",
    "staff" => "Staff",
    "other" => "Other"
  }.freeze

  PROFILE_ATTRIBUTES = %i[first_name last_name affiliation position position_type].freeze

  # [label, value] pairs for a position type select.
  def self.position_type_options
    position_types.keys.map { |key| [ POSITION_TYPE_LABELS.fetch(key), key ] }
  end

  has_many :admins, dependent: :destroy
  has_many :direct_admin_collections, through: :admins, source: :collection

  normalizes :email, with: ->(email) { email.strip.downcase }
  normalizes :first_name, :last_name, :affiliation, :position, with: ->(value) { value.strip }

  validates :email, presence: true,
                    uniqueness: { case_sensitive: false },
                    format: { with: URI::MailTo::EMAIL_REGEXP }
  # Accounts can be created from just an email (e.g. when someone is made a
  # collection admin), so the profile is only required where people fill it in:
  # signing up and editing their profile.
  validates(*PROFILE_ATTRIBUTES, presence: true, on: :profile)

  def profile_complete?
    PROFILE_ATTRIBUTES.all? { |attribute| public_send(attribute).present? }
  end

  def full_name
    [ first_name, last_name ].compact_blank.join(" ").presence || email
  end

  def description
    [ position, affiliation ].compact_blank.join(" at ")
  end
end
