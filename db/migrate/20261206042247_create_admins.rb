class CreateAdmins < ActiveRecord::Migration[8.1]
  def change
    create_table :admins, id: :uuid do |t|
      t.references :collection, type: :uuid, null: false, foreign_key: { on_delete: :cascade }
      t.references :user, type: :uuid, null: false, foreign_key: { on_delete: :cascade }

      t.timestamps
    end
    add_index :admins, [ :collection_id, :user_id ], unique: true
  end
end
