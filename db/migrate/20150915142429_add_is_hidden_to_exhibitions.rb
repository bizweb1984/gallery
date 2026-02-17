class AddIsHiddenToExhibitions < ActiveRecord::Migration
  def change
    add_column :exhibitions, :is_hidden, :boolean, default: false
  end
end
