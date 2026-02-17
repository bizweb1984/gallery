class RenameIsDefaultOnPhotos < ActiveRecord::Migration
  def change
    rename_column :photos, :is_defalut, :is_default
  end
end
