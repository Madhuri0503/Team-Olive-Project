class BackfillUserInRequests < ActiveRecord::Migration[7.0]
  def up
    default_user = User.first # Replace with a specific user if needed
    Request.update_all(user_id: default_user&.id)
  end

  def down
    Request.update_all(user_id: nil)
  end
end
