# == Schema Information
#
# Table name: classifications
#
#  id                      :integer          not null, primary key
#  primary_name            :string           not null
#  primary_scientific_name :string           not null
#  phylogenetic_tree_file  :text
#  habitat_file            :text
#  taxonomic_hierarchy     :json
#  subclassifications      :json
#  created_at              :datetime         not null
#  updated_at              :datetime         not null
#
# Indexes
#
#  index_classifications_on_primary_name             (primary_name) UNIQUE
#  index_classifications_on_primary_scientific_name  (primary_scientific_name)
#

class Classification < ApplicationRecord
  # バリデーション
  validates :name, presence: true, uniqueness: true
  validates :scientific_name, presence: true

  # アソシエーション
  has_many :classification_taxonomies, dependent: :destroy
  has_many :taxonomic_ranks, through: :classification_taxonomies
  has_many :subclassifications, dependent: :destroy

  # 分類階層構造をJSONとして保存
  serialize :taxonomic_hierarchy, JSON
  serialize :subclassifications, JSON

  # 分類階層構造の取得メソッド
  def self.create_from_wikipedia(name)
    wikipedia_data = WikipediaService.fetch_classification(name)
    return nil if wikipedia_data[:error]

    ActiveRecord::Base.transaction do
      classification = create(
        name: name,
        scientific_name: wikipedia_data['綱']&.dig(:scientific_name)
      )

      # 分類階層構造の作成
      wikipedia_data.each do |rank, data|
        next if rank == '下位分類'
        
        taxonomic_rank = TaxonomicRank.find_or_create_by!(
          name: rank,
          scientific_name: rank,
          rank_order: get_rank_order(rank),
          is_required: is_required_rank?(rank)
        )

        classification.classification_taxonomies.create!(
          taxonomic_rank: taxonomic_rank,
          japanese_name: data[:japanese_name],
          scientific_name: data[:scientific_name]
        )
      end

      # 下位分類の作成
      if wikipedia_data['下位分類']
        wikipedia_data['下位分類'].each_with_index do |data, index|
          classification.subclassifications.create!(
            japanese_name: data[:japanese_name],
            scientific_name: data[:scientific_name],
            order: index
          )
        end
      end

      classification
    end
  end

  # 分類階層構造の更新メソッド
  def update_from_wikipedia
    wikipedia_data = WikipediaService.fetch_classification(name)
    return false if wikipedia_data[:error]

    # 分類階層構造の更新
    hierarchy = {}
    wikipedia_data.each do |rank, data|
      next if rank == '下位分類'
      hierarchy[rank] = {
        japanese_name: data[:japanese_name],
        scientific_name: data[:scientific_name]
      }
    end

    # 下位分類の更新
    subclassifications = wikipedia_data['下位分類'] ? [wikipedia_data['下位分類']] : []

    update(
      scientific_name: wikipedia_data['綱']&.dig(:scientific_name),
      taxonomic_hierarchy: hierarchy,
      subclassifications: subclassifications
    )
  end

  private

  def self.get_rank_order(rank)
    {
      'ドメイン' => 1,
      '界' => 2,
      '門' => 3,
      '亜門' => 4,
      '綱' => 5,
      '目' => 6,
      '科' => 7,
      '属' => 8,
      '種' => 9
    }[rank] || 99
  end

  def self.is_required_rank?(rank)
    ['界', '門', '綱'].include?(rank)
  end
end 
