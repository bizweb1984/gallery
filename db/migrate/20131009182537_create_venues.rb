class CreateVenues < ActiveRecord::Migration
  def change
    create_table :venues do |t|
      t.string :venue_name
      t.integer :addres_id
      t.integer :contact_id
      t.integer :note_id

      t.timestamps
    end
  end
end
