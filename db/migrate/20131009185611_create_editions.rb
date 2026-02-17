class CreateEditions < ActiveRecord::Migration
  def change
    create_table :editions do |t|
      t.integer :work_id
      t.integer :owner_id
      t.integer :edition_number
      t.integer :editions
      t.string :publisher

      t.timestamps
    end
  end
end
