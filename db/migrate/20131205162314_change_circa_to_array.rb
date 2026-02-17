class ChangeCircaToArray < ActiveRecord::Migration
  def change
    add_column :works, :circa, :string, :limit => 10
    remove_column :works, :circa_begin, :integer
    remove_column :works, :circa_end, :integer
  end
end
