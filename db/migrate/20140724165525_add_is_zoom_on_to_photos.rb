class AddIsZoomOnToPhotos < ActiveRecord::Migration
  def change
    add_column :photos, :is_zoom_on, :boolean, :default => false
  end
end
