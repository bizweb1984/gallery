class RevertCircaBackToInteger < ActiveRecord::Migration
  def change
    remove_column :works, :circa, :string
    add_column :works, :circa_begin, :integer
    add_column :works, :circa_end, :integer
  end
end
