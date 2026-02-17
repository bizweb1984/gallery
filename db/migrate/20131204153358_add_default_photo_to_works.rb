class AddDefaultPhotoToWorks < ActiveRecord::Migration
  def change
    add_column :works, :default_photo_id, :integer
  end
end
