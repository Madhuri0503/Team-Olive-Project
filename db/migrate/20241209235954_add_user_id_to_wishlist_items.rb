class AddUserIdToWishlistItems < ActiveRecord::Migration[7.0]
  def change
    add_reference :wishlist_items, :user, null: false, foreign_key: true
  end
end
