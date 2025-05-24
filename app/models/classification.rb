# == Schema Information
#
# Table name: classifications
#
#  id                     :integer          not null, primary key
#  name                   :string           not null
#  scientific_name        :string           not null
#  phylogenetic_tree_file :text
#  habitat_file           :text
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#
# Indexes
#
#  index_classifications_on_name             (name) UNIQUE
#  index_classifications_on_scientific_name  (scientific_name)
#

class Classification < ApplicationRecord
  # バリデーション
  validates :name, presence: true, uniqueness: true
  validates :scientific_name, presence: true

  # アソシエーション
  has_many :synonyms

  # 分類階層構造の取得メソッド
  def self.create_from_catalogue_of_life(name)
    Rails.logger.info("Creating classification from Catalogue of Life for: #{name}")
    col_data = CatalogueOfLifeService.fetch_classification(name)
    Rails.logger.info("Catalogue of Life data: #{col_data.inspect}")

    return nil if col_data[:error]

    ActiveRecord::Base.transaction do
      classification = new(
        name: name,
        scientific_name: col_data[:scientific_name]
      )

      if classification.save
        Rails.logger.info("Classification saved successfully")
        # シノニムの作成
        if col_data[:synonyms]
          col_data[:synonyms].each do |synonym|
            classification.synonyms.create!(
              name: synonym[:name],
              name_type: synonym[:type]
            )
          end
          Rails.logger.info("Created #{col_data[:synonyms].size} synonyms")
        end
        classification
      else
        Rails.logger.error("Failed to save classification: #{classification.errors.full_messages.join(', ')}")
        nil
      end
    end
  end

  # 分類階層構造の更新メソッド
  def update_from_catalogue_of_life
    col_data = CatalogueOfLifeService.fetch_classification(name)
    return false if col_data[:error]

    ActiveRecord::Base.transaction do
      # 基本情報の更新
      if update(
        scientific_name: col_data[:scientific_name]
      )
        # シノニムの更新
        synonyms.destroy_all
        if col_data[:synonyms]
          col_data[:synonyms].each do |synonym|
            synonyms.create!(
              name: synonym[:name],
              name_type: synonym[:type]
            )
          end
        end
        true
      else
        false
      end
    end
  end
end 
