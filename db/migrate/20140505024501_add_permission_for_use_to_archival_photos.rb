class AddPermissionForUseToArchivalPhotos < ActiveRecord::Migration
  def change
    add_column :archival_photos, :permission_for_use, :boolean, default: false
  end
end
