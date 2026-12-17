# == Schema Information
#
# Table name: cart_items
#
#  id         :bigint           not null, primary key
#  quantity   :integer          default(1)
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  cart_id    :bigint           not null
#  dragon_id  :bigint           not null
#
# Indexes
#
#  index_cart_items_on_cart_id    (cart_id)
#  index_cart_items_on_dragon_id  (dragon_id)
#
# Foreign Keys
#
#  fk_rails_...  (cart_id => carts.id)
#  fk_rails_...  (dragon_id => dragons.id)
#
class CartItem < ApplicationRecord
  belongs_to :cart   # Singular form of the association
  belongs_to :dragon
  validates :dragon_id, presence: true
  validates :quantity, numericality: { greater_than_or_equal_to: 1 }

end
