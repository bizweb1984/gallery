class AddIsPublicToProvenances < ActiveRecord::Migration
  def change
    add_column :provenances, :is_public, :boolean, default: false
  end
end
