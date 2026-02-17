class ChangeDateTakenOnArchivalPhotos < ActiveRecord::Migration
  def up
    change_column :archival_photos, :date_taken, :integer
  end

  def down
    change_column :archival_photos, :date_taken, :date
  end
end
