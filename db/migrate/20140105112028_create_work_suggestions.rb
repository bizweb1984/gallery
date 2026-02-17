class CreateWorkSuggestions < ActiveRecord::Migration
  def change
    create_table :work_suggestions do |t|
      t.integer :user_id
      t.text :message

      t.timestamps
    end
  end
end
