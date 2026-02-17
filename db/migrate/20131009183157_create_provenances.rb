class CreateProvenances < ActiveRecord::Migration
  def change
    create_table :provenances do |t|
      t.integer :work_id
      t.integer :owner_id
      t.date :date_acquired
      t.date :date_transfered
      t.integer :note_id
      t.integer :edition_id

      t.timestamps
    end
  end
end
