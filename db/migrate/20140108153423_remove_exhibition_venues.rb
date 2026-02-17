class RemoveExhibitionVenues < ActiveRecord::Migration
  def change
    drop_table :exhibition_venues
  end
end
