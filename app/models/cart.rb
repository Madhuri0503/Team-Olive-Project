# == Schema Information
#
# Table name: carts
#
#  id         :bigint           not null, primary key
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  user_id    :bigint           not null
#
# Indexes
#
#  index_carts_on_user_id  (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
class Cart < ApplicationRecord
  belongs_to :user, optional:true
  has_many :cart_items, dependent: :destroy
  has_many :dragons, through: :cart_items

  # Corrected total_price method to use the dragon's price
  def total_price
    cart_items.joins(:dragon).sum('cart_items.quantity * dragons.price')
  end

  end
  
