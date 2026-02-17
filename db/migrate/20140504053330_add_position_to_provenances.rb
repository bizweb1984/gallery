class AddPositionToProvenances < ActiveRecord::Migration
  def change
    add_column :provenances, :position, :integer
  end
end
