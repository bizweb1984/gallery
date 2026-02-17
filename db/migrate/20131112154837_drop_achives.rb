class DropAchives < ActiveRecord::Migration
  def change
    drop_table :achives
  end
end
