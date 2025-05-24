class CreateSynonyms < ActiveRecord::Migration[8.0]
  def change
    create_table :synonyms do |t|
      t.references :classification, null: false, foreign_key: true
      t.string :name, null: false, comment: '分類名'
      t.string :name_type, null: false, comment: '分類名のタイプ'

      t.timestamps
    end

    add_index :synonyms, :name, unique: true, comment: '名前の一意性を保証'
  end
end 