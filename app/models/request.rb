# == Schema Information
#
# Table name: requests
#
#  id           :bigint           not null, primary key
#  city         :string
#  name         :string
#  purchaseitem :string
#  query        :string
#  state        :string
#  status       :string           default("Processing")
#  zipcode      :integer
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  user_id      :bigint
#
# Indexes
#
#  index_requests_on_user_id  (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
class Request < ApplicationRecord
    has_many :feedbacks, dependent: :destroy
    belongs_to :dragon, optional: true
    belongs_to :user
end
