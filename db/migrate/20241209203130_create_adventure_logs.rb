class CreateAdventureLogs < ActiveRecord::Migration[7.0]
  def change
    create_table :adventure_logs do |t|
      t.string :name
      t.text :description
      t.date :date
      t.string :location
      t.string :status

      t.timestamps
    end
  end
end
