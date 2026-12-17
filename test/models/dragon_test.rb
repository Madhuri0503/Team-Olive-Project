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
require "test_helper"

class DragonTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
