class ChangeVenueContactToHasMany < ActiveRecord::Migration
  def up
    create_table :contact_venues do |t|
      t.integer :contact_id, null: false, index: true
      t.integer :venue_id, null: false, index: true
    end
    add_index :contact_venues, [:contact_id, :venue_id]
    Venue.where.not(contact_id: nil).find_each do |venue|
      ContactVenue.create(
        contact_id: venue.contact_id,
        venue_id: venue.id
      )
    end
  end

  def down
    drop_table :contact_venues
  end
end
