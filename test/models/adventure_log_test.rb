# == Schema Information
#
# Table name: adventure_logs
#
#  id          :bigint           not null, primary key
#  date        :date
#  description :text
#  location    :string
#  name        :string
#  status      :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  user_id     :bigint           not null
#
# Indexes
#
#  index_adventure_logs_on_user_id  (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
require "test_helper"

class AdventureLogTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
