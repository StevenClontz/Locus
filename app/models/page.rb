class Page < ApplicationRecord
  belongs_to :collection
  enum :visibility, { private: 0, unlisted: 1, public: 2 }, suffix: true

  validates :title, presence: true

  default_scope { order(:order, :title) }
end
