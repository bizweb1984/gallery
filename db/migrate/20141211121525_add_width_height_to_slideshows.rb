class AddWidthHeightToSlideshows < ActiveRecord::Migration
  def change
    add_column :slideshows, :width, :integer, :limit => 1, :default => 1
    add_column :slideshows, :height, :integer, :limit => 1, :default => 1
  end
end
