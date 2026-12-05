class CreateCollections < ActiveRecord::Migration[8.1]
  def change
    create_table :collections, id: :uuid do |t|
      t.string :title, null: false
      t.string :short_title, null: false
      t.string :description
      t.text :content
      t.string :ancestry, null: false, default: "/", collation: "C"
      t.string :subcollection_name, null: false, default: "Subcollection"
      t.integer :order
      t.string :time_zone
      t.string :icon_url
      t.string :banner_url
      t.string :theme_color

      t.timestamps
    end
    add_index :collections, :ancestry
  end
end
