# == Schema Information
#
# Table name: reviews
#
#  id         :bigint           not null, primary key
#  content    :text
#  rating     :integer
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  dragon_id  :bigint           not null
#
# Indexes
#
#  index_reviews_on_dragon_id  (dragon_id)
#
# Foreign Keys
#
#  fk_rails_...  (dragon_id => dragons.id)
#
require "test_helper"

class ReviewTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
