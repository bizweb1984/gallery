class CreateOriginalVerboseEntries < ActiveRecord::Migration
  def change
    create_table :original_verbose_entries do |t|
      t.integer :bibliography_id, index: true
      t.text :entry

      t.timestamps
    end
  end
end
