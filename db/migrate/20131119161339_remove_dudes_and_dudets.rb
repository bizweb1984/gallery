class RemoveDudesAndDudets < ActiveRecord::Migration
  def change
    drop_table :dudes
    drop_table :dudets
  end
end
