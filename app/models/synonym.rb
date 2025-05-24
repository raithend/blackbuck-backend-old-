# == Schema Information
#
# Table name: synonyms
#
#  id                :integer          not null, primary key
#  classification_id :integer          not null
#  name              :string           not null
#  name_type         :string           not null
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#
# Indexes
#
#  index_synonyms_on_classification_id  (classification_id)
#  index_synonyms_on_name               (name) UNIQUE
#

class Synonym < ApplicationRecord
  belongs_to :classification

  validates :name, presence: true, uniqueness: { scope: :classification_id }
  validates :name_type, presence: true, inclusion: { in: %w[japanese scientific] }
end 