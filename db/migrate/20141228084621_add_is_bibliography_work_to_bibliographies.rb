class AddIsBibliographyWorkToBibliographies < ActiveRecord::Migration
  def change
    add_column :bibliographies, :is_bibliography_work, :boolean, default: false
  end
end
