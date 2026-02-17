class CreateExhibitionVenues < ActiveRecord::Migration
  def change
    create_table :exhibition_venues do |t|
      t.integer :exhibition_id
      t.date :opening_date
      t.date :closing_date
      t.integer :venue_id

      t.timestamps
    end
  end
end
