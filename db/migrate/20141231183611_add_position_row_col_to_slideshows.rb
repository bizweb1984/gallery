class AddPositionRowColToSlideshows < ActiveRecord::Migration
  def change
    add_column :slideshows, :data_row, :integer, :limit => 1, :default => 1
    add_column :slideshows, :data_col, :integer, :limit => 1, :default => 1
  end
end
