class AddDefaultPhotoIdToVenues < ActiveRecord::Migration
  def change
    add_column :venues, :default_photo_id, :integer
  end
end
