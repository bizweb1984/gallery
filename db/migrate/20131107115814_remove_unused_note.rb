class RemoveUnusedNote < ActiveRecord::Migration
  def change
    remove_column :works, :note_id
    remove_column :exhibitions, :note_id
    remove_column :venues, :note_id
    remove_column :owners, :note_id
    remove_column :provenances, :note_id
    remove_column :contacts, :note_id
    remove_column :achives, :note_id
    remove_column :references, :note_id
  end
end
