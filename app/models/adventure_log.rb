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
class AdventureLog < ApplicationRecord
  belongs_to :user, optional:true
  has_many :comments, dependent: :destroy
  has_many :adventure_log_shares, class_name: 'AdventureLogShares', dependent: :destroy
  has_many :shared_users, through: :adventure_log_shares, source: :user
  
  # Validations
  validates :name, :description, :location, :date, presence: true  # Ensures none of the fields are empty
  validate :date_in_the_past

  private

  # Custom validation to ensure the date is not in the future
  def date_in_the_past
    if date.present? && date > Date.today
      errors.add(:date, "can't be in the future")
    end
  end
end
