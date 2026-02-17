class AddShortEntryToBibliographies < ActiveRecord::Migration
  def change
    add_column :bibliographies, :short_entry, :text
  end
end
