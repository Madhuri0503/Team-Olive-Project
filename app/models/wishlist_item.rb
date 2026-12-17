# == Schema Information
#
# Table name: wishlist_items
#
#  id         :bigint           not null, primary key
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  dragon_id  :bigint           not null
#  user_id    :bigint           not null
#
# Indexes
#
#  index_wishlist_items_on_dragon_id  (dragon_id)
#  index_wishlist_items_on_user_id    (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (dragon_id => dragons.id)
#  fk_rails_...  (user_id => users.id)
#
class WishlistItem < ApplicationRecord
  belongs_to :user, optional: true
  belongs_to :dragon
end
