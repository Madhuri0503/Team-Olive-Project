class CreateWishlistItems < ActiveRecord::Migration[7.0]
  def change
    create_table :wishlist_items do |t|
      t.references :dragon, null: false, foreign_key: true

      t.timestamps
    end
  end
end
