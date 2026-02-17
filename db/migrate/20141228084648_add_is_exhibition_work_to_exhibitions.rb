class AddIsExhibitionWorkToExhibitions < ActiveRecord::Migration
  def change
    add_column :exhibitions, :is_exhibition_work, :boolean, default: false
  end
end
