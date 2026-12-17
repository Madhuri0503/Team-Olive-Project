class CreateAdventureLogShares < ActiveRecord::Migration[7.0]
  def change
    create_table :adventure_log_shares do |t|
      t.references :adventure_log, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
