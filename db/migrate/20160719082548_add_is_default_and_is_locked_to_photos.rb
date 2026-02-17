class AddIsDefaultAndIsLockedToPhotos < ActiveRecord::Migration
  def change
    add_column :photos, :is_defalut, :boolean, :default => false
    add_column :photos, :is_locked, :boolean, :default => false
  end
end
