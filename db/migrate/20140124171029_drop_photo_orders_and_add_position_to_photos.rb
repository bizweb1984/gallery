class DropPhotoOrdersAndAddPositionToPhotos < ActiveRecord::Migration
  def change
    drop_table :photo_orders
    add_column :photos, :position, :integer
  end
end
