class SetZoomAndLockDefault < ActiveRecord::Migration
  def up
    change_column :photos, :is_zoom_on, :boolean, default: true
    change_column :photos, :is_locked, :boolean, default: true
  end

  def down
    change_column :photos, :is_zoom_on, :boolean, default: false
    change_column :photos, :is_locked, :boolean, default: false
  end
end
