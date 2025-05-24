# == Schema Information
#
# Table name: post_images
#
#  id         :integer          not null, primary key
#  url        :string           not null
#  post_id    :integer          not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_post_images_on_post_id  (post_id)
#

class PostImage < ApplicationRecord
  belongs_to :post

  validates :url, presence: true
end
