# == Schema Information
#
# Table name: adventure_log_shares
#
#  id               :bigint           not null, primary key
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  adventure_log_id :bigint           not null
#  user_id          :bigint           not null
#
# Indexes
#
#  index_adventure_log_shares_on_adventure_log_id  (adventure_log_id)
#  index_adventure_log_shares_on_user_id           (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (adventure_log_id => adventure_logs.id)
#  fk_rails_...  (user_id => users.id)
#
class AdventureLogShares < ApplicationRecord
    belongs_to :adventure_log
    belongs_to :user
  end
