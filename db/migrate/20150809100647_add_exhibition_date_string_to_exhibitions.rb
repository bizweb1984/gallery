class AddExhibitionDateStringToExhibitions < ActiveRecord::Migration
  def change
    add_column :exhibitions, :exhibition_date_string, :string
  end
end
