class AddVenueIdToBibliographies < ActiveRecord::Migration
  def change
    add_column :bibliographies, :venue_id, :integer
  end
end
