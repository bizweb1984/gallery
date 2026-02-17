class ChangeColumnWorksSigned < ActiveRecord::Migration
  def up
  	change_column :works, :signed, :text
  end

  def down
  	change_column :works, :signed, :string
  end
end
