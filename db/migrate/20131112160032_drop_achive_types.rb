class DropAchiveTypes < ActiveRecord::Migration
  def change
    drop_table :achive_types
  end
end
