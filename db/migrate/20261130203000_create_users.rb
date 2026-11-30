class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :name, null: false
      t.string :email, null: false
      t.string :password_digest, null: false
      t.string :country, null: false
      t.string :organisation, null: false
      t.text :purpose_for_download, null: false
      t.string :position, null: false

      t.timestamps
    end

    add_index :users, :email, unique: true
  end
end
