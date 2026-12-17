# == Schema Information
#
# Table name: dragons
#
#  id         :bigint           not null, primary key
#  ability    :string
#  category   :string
#  color      :string
#  name       :string
#  on_sale    :boolean
#  price      :decimal(, )
#  size       :string
#  speed      :integer
#  views      :integer
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
class Dragon < ApplicationRecord
    has_many :wishlist_items
    has_many :reviews
    has_many :order_items
    has_many :orders, through: :order_items
    has_many :requests
    def average_rating
        if reviews.any?
          reviews.average(:rating).to_f.round(2) # Calculate average and round to 2 decimal places
        else
          0.0 # Return 0.0 if there are no reviews
        end
      end
      has_many :cart_items
    has_many :carts, through: :cart_items
    belongs_to :user, optional:true
end
