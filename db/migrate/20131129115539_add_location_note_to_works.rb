class AddLocationNoteToWorks < ActiveRecord::Migration
  def change
    add_column :works, :location_note, :string
  end
end
