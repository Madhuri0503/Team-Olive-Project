class AddViewsToDragons < ActiveRecord::Migration[7.0]
  def change
    add_column :dragons, :views, :integer
  end
end
