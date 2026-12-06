# Makes a user an administrator of a collection and everything beneath it.
class Admin < ApplicationRecord
  belongs_to :collection
  belongs_to :user

  validates :user_id, uniqueness: { scope: :collection_id }
end
