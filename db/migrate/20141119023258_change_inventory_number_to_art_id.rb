class ChangeInventoryNumberToArtId < ActiveRecord::Migration
  def up
    rename_column :works, :inventory_number, :art_id
    change_column :works, :art_id, :integer
  end

  def down
    rename_column :works, :art_id, :inventory_number
    change_column :works, :inventory_number, :string
  end
end
