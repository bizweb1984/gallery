class ChangeWidthAndHeightOnWorks < ActiveRecord::Migration
  def up
    change_column :works, :width, :float
    change_column :works, :height, :float
  end

  def down
    change_column :works, :height, :string
    change_column :works, :width, :string
  end
end
