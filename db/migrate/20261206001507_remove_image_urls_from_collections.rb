class RemoveImageUrlsFromCollections < ActiveRecord::Migration[8.1]
  def change
    remove_column :collections, :icon_url, :string
    remove_column :collections, :banner_url, :string
  end
end
