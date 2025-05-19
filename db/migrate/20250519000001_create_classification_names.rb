class CreateClassificationNames < ActiveRecord::Migration[8.0]
  def change
    create_table :classification_names do |t|
      t.references :classification, null: false, foreign_key: true
      t.string :name, null: false, comment: '分類名'

      t.timestamps
    end

    add_index :classification_names, :name, unique: true, comment: '名前の一意性を保証'
  end
end 