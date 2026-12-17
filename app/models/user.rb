# frozen_string_literal: true

# == Schema Information
#
# Table name: users
#
#  id                     :bigint           not null, primary key
#  admin                  :boolean          default(FALSE)
#  email                  :string           default(""), not null
#  encrypted_password     :string           default(""), not null
#  remember_created_at    :datetime
#  reset_password_sent_at :datetime
#  reset_password_token   :string
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#
# Indexes
#
#  index_users_on_email                 (email) UNIQUE
#  index_users_on_reset_password_token  (reset_password_token) UNIQUE
#
class User < ApplicationRecord
  has_one :cart
  has_many :orders
  has_many :addresses
  has_many :payments
  has_many :wishlist_items
  has_many :dragons, through: :wishlist_items
  has_many :comments, dependent: :destroy
  has_many :feedbacks, dependent: :destroy
  has_many :adventure_logs # Logs owned by the user
  has_many :adventure_log_shares, class_name: 'AdventureLogShares', dependent: :destroy
  has_many :shared_logs, through: :adventure_log_shares, source: :adventure_log
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
end
