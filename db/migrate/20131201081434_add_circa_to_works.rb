class AddCircaToWorks < ActiveRecord::Migration
  def change
    add_column :works, :is_circa, :boolean
    add_column :works, :circa_begin, :year
    add_column :works, :circa_end, :year
  end
end
