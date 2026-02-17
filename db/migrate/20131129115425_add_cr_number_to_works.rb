class AddCrNumberToWorks < ActiveRecord::Migration
  def change
    add_column :works, :cr_number, :string
  end
end
