class CreateClassifications < ActiveRecord::Migration[8.0]
  def change
    create_table :classifications do |t|
      # 基本情報
      t.string :primary_name, null: false, comment: '主要な分類名（日本語）'
      t.string :primary_scientific_name, null: false, comment: '主要な学名'

      # YAMLファイル
      t.text :phylogenetic_tree_file, comment: '系統樹のYAMLデータ'
      t.text :habitat_file, comment: '生息地情報のYAMLデータ'

      # 分類階層構造（JSON）
      t.json :taxonomic_hierarchy, comment: '分類階層構造（ドメインから綱まで）'
      t.json :subclassifications, comment: '下位分類の情報'

      t.timestamps
    end

    # インデックス
    add_index :classifications, :primary_name, unique: true, comment: '主要な分類名の一意性を保証'
    add_index :classifications, :primary_scientific_name, comment: '主要な学名での検索を高速化'
  end
end 