class AddParentIdToExhibitions < ActiveRecord::Migration
  def change
    add_column :exhibitions, :parent_id, :integer
  end
end
