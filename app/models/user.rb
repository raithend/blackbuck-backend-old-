# == Schema Information
#
# Table name: users
#
#  id         :integer          not null, primary key
#  uuid       :string           not null
#  account_id :string           not null
#  username   :string           not null
#  avatar_url :string
#  header_url :string
#  bio        :text
#  activated  :boolean          default(FALSE), not null
#  admin      :boolean          default(FALSE), not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_users_on_uuid  (uuid)
#


class User < ApplicationRecord
  # has_many :posts, dependent: :destroy
  # has_many :likes, dependent: :destroy
  # has_many :active_relationships,  class_name: 'FollowUser',
  #                                  foreign_key: 'follower_id',
  #                                  dependent: :destroy
  # has_many :passive_relationships, class_name: 'FollowUser',
  #                                  foreign_key: 'followee_id',
  #                                  dependent: :destroy
  # has_many :followees, through: :active_relationships
  # has_many :followers, through: :passive_relationships

  validates :account_id, presence: true, uniqueness: true
  validates :uuid, presence: true, uniqueness: true
  validates :username, presence: true


  # def self.new_token
  #   SecureRandom.urlsafe_base64
  # end

  # # 永続的セッションのためにユーザーをデータベースに記憶する
  # def remember
  #   self.remember_token = User.new_token
  #   update_attribute(:remember_digest, User.digest(remember_token))
  #   remember_digest
  # end

  # # セッションハイジャック防止のためにセッショントークンを返す
  # # この記憶ダイジェストを再利用しているのは単に利便性のため
  # def session_token
  #   remember_digest || remember
  # end

  # # 渡されたトークンがダイジェストと一致したらtrueを返す
  # # 渡されたトークンがダイジェストと一致したらtrueを返す
  # def authenticated?(attribute, token)
  #   digest = send("#{attribute}_digest")
  #   return false if digest.nil?

  #   BCrypt::Password.new(digest).is_password?(token)
  # end

  # # ユーザーのログイン情報を破棄する
  # def forget
  #   update_attribute(:remember_digest, nil)
  # end

  # # アカウントを有効にする
  # def activate
  #   update_attribute(:activated,    true)
  #   update_attribute(:activated_at, Time.zone.now)
  # end


  # # ユーザーをフォローする
  # def follow(other_user)
  #   followees << other_user unless self == other_user
  # end

  # # ユーザーをフォロー解除する
  # def unfollow(other_user)
  #   followees.delete(other_user)
  # end

  # # 現在のユーザーが他のユーザーをフォローしていればtrueを返す
  # def following?(other_user)
  #   followees.include?(other_user)
  # end
end
