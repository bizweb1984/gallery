class CreateWorkChanges < ActiveRecord::Migration
  def change
    create_table :work_changes do |t|
      t.integer :user_id
      t.integer :work_id
      t.text :content

      t.timestamps
    end
  end
end
