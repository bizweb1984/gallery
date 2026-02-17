class RenameExerptIdOnExhibitions < ActiveRecord::Migration
  def change
    rename_column :exhibitions, :exerpt_id, :excerpt_id
  end
end
