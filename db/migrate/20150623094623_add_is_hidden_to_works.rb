class AddIsHiddenToWorks < ActiveRecord::Migration
  def change
    add_column :works, :is_hidden, :boolean, default: false
  end
end
