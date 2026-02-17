class AddMediumTypeIdToWorks < ActiveRecord::Migration
  def change
    add_column :works, :medium_type_id, :integer
  end
end
