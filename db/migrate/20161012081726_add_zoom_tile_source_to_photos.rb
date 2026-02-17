class AddZoomTileSourceToPhotos < ActiveRecord::Migration
  def change
    add_column :photos, :zoom_tile_source, :string
  end
end
