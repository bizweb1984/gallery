class AddIsImportantToBibliographies < ActiveRecord::Migration
  def change
    add_column :bibliographies, :is_important, :boolean, default: false
  end
end
