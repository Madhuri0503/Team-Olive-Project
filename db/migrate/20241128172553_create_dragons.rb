class CreateDragons < ActiveRecord::Migration[7.0]
  def change
    create_table :dragons do |t|
      t.string :name
      t.string :size
      t.integer :speed
      t.string :ability
      t.decimal :price
      t.boolean :on_sale

      t.timestamps
    end
  end
end
