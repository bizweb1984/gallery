class CreateReferenceWorks < ActiveRecord::Migration
  def change
    create_table :reference_works do |t|
      t.integer :work_id
      t.integer :reference_id

      t.timestamps
    end
  end
end
