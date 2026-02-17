class AddIsViewableToPhotos < ActiveRecord::Migration
  def change
    add_column :photos, :is_viewable, :boolean, :default => false
  end
end
