class RenameColumnBibliograpyId < ActiveRecord::Migration
  def change
    rename_column :bibliography_works, :bibliograpy_id, :bibliography_id
  end
end
