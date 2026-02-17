class AddVerboseEntryToBibliographiesAndRenameOldVerboseEntryColumn < ActiveRecord::Migration
  def change
    rename_column :bibliographies, :verbose_entry, :virtual_entry
    add_column :bibliographies, :verbose_entry, :text
  end
end
