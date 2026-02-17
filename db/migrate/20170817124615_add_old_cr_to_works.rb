class AddOldCrToWorks < ActiveRecord::Migration
  def change
    add_column :works, :old_cr, :string
  end
end
