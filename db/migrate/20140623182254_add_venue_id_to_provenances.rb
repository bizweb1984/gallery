class AddVenueIdToProvenances < ActiveRecord::Migration
  def change
    add_column :provenances, :venue_id, :integer
  end
end
