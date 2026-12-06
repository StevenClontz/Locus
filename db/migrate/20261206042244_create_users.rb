class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    enable_extension "citext"

    create_table :users, id: :uuid do |t|
      t.citext :email, null: false
      t.boolean :site_admin, null: false, default: false

      # Profile (required at sign-up and when editing the profile)
      t.string :first_name
      t.string :last_name
      t.string :affiliation
      t.string :position
      t.integer :position_type

      # Devise :rememberable
      t.datetime :remember_created_at

      # Devise :trackable (current_sign_in_at also makes sign-in links single-use)
      t.integer :sign_in_count, null: false, default: 0
      t.datetime :current_sign_in_at
      t.datetime :last_sign_in_at
      t.string :current_sign_in_ip
      t.string :last_sign_in_ip

      t.timestamps
    end
    add_index :users, :email, unique: true
  end
end
