class AddPrivateNoteToWorks < ActiveRecord::Migration
  def change
    add_column :works, :private_note, :text
  end
end
