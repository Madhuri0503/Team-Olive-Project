# == Schema Information
#
# Table name: order_items
#
#  id         :bigint           not null, primary key
#  quantity   :integer
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  dragon_id  :bigint           not null
#  order_id   :bigint           not null
#
# Indexes
#
#  index_order_items_on_dragon_id  (dragon_id)
#  index_order_items_on_order_id   (order_id)
#
# Foreign Keys
#
#  fk_rails_...  (dragon_id => dragons.id)
#  fk_rails_...  (order_id => orders.id)
#
class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :dragon
end
