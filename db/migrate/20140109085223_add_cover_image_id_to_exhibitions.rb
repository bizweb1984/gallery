class AddCoverImageIdToExhibitions < ActiveRecord::Migration
  def change
    add_column :exhibitions, :cover_image_id, :integer
  end
end
