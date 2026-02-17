class AddMediumTypeIdToArchives < ActiveRecord::Migration
  def change
    add_column :archives, :medium_type_id, :integer
  end
end
