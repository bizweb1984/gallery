class RenameReferenceToBibliography < ActiveRecord::Migration
  def change
    rename_table :references, :bibliographies
    rename_column :bibliographies, :reference, :bibliography
    rename_column :bibliographies, :reference_type_id, :bibliography_type_id
    rename_table :reference_types, :bibliography_types
    rename_column :bibliography_types, :reference_type, :bibliography_type
    rename_table :reference_works, :bibliography_works
    rename_column :bibliography_works, :reference_id, :bibliograpy_id

  end
end
