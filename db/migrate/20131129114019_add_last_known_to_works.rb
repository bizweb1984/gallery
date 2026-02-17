class AddLastKnownToWorks < ActiveRecord::Migration
  def change
    add_column :works, :last_known_location, :string
    add_column :works, :last_known_date, :date
  end
end
