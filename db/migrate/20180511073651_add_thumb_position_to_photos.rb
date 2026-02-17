class AddThumbPositionToPhotos < ActiveRecord::Migration
  def change
    add_column :photos, :thumb_position, :integer, null: false, default: 0
  end
end
