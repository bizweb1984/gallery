class AddVenueIdOpeningAndClosingDateToExhibitions < ActiveRecord::Migration
  def change
    add_column :exhibitions, :venue_id, :integer
    add_column :exhibitions, :opening_date, :date
    add_column :exhibitions, :closing_date, :date
  end
end
