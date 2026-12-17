class CreateRequests < ActiveRecord::Migration[7.0]
  def change
    create_table :requests do |t|
      t.string :name
      t.string :purchaseitem
      t.string :query
      t.string :city
      t.string :state
      t.integer :zipcode

      t.timestamps
    end
  end
end
