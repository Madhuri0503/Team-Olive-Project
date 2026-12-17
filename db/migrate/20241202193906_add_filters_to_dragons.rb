class AddFiltersToDragons < ActiveRecord::Migration[7.0]
  def change
    add_column :dragons, :category, :string
    # Comment or remove the next line
    # add_column :dragons, :size, :string
    add_column :dragons, :color, :string
  end
end
