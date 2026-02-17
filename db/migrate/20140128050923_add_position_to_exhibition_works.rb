class AddPositionToExhibitionWorks < ActiveRecord::Migration
  def change
    add_column :exhibition_works, :position, :integer
  end
end
