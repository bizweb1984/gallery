class AddIsProcessVerboseEntryToBibliographies < ActiveRecord::Migration
  def change
    add_column :bibliographies, :is_process_verbose_entry, :boolean, default: true
  end
end
