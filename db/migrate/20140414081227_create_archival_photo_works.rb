class CreateArchivalPhotoWorks < ActiveRecord::Migration
  def change
    create_table :archival_photo_works do |t|
      t.integer :work_id
      t.integer :archival_photo_id
      t.integer :position

      t.timestamps
    end
  end
end
