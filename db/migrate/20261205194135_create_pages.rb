class CreatePages < ActiveRecord::Migration[8.1]
  def change
    create_table :pages, id: :uuid do |t|
      t.references :collection, type: :uuid, null: false, foreign_key: true
      t.string :title, null: false, default: "New Page"
      t.text :content, null: false, default: "Page content goes here."
      t.integer :visibility, null: false, default: 2
      t.integer :order

      t.timestamps
    end
  end
end
