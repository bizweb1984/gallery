class RenameExhibitionWorks < ActiveRecord::Migration
  def change
    rename_table :exhibiton_works, :exhibition_works
  end
end
