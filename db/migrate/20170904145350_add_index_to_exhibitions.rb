class AddIndexToExhibitions < ActiveRecord::Migration
  def change
    add_index :exhibitions, :opening_date
    add_index :exhibitions, :closing_date
  end
end
