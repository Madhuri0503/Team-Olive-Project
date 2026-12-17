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
class Review < ApplicationRecord
  belongs_to :dragon

  # Validate rating if present
  validates :rating, inclusion: { in: 1..5, message: "must be between 1 and 5" }, allow_nil: true

  # Validate content length if present
  validates :content, length: { maximum: 500, message: "cannot exceed 500 characters" }, allow_blank: true

  # Custom validation to require at least one field
  validate :rating_or_content_present

  private

  def rating_or_content_present
    if rating.blank? && content.blank?
      errors.add(:base, "You must provide either a rating or a review.")
    end
  end

end
