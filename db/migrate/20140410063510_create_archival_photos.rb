class CreateArchivalPhotos < ActiveRecord::Migration
  def change
    create_table :archival_photos do |t|
      t.string :title
      t.string :location
      t.date :date_taken
      t.integer :contact_id
      t.text :subject
      t.string :negative_id
      t.string :storage_location

      t.timestamps
    end
  end
end
