class AddPositionToBibliographyWorks < ActiveRecord::Migration
  def change
    add_column :bibliography_works, :position, :integer
  end
end
