class CreateUsers < ActiveRecord::Migration[8.0]
  def change
    create_table :users do |t|
      t.string :uuid, null: false
      t.string :account_id, null: false
      t.string :username, null: false
      t.string :avatar_url
      t.string :header_url
      t.string :bio
      t.boolean :activated, null: false, default: false
      t.boolean :admin, null: false, default: false

      t.timestamps

      t.index :uuid, unique: true
      t.index :account_id, unique: true
    end
  end
end
