class AddIndexesForWorks < ActiveRecord::Migration
  def change
    add_index :works, :is_hidden
    add_index :works, :title
    add_index :works, :cr_number
  end
end
