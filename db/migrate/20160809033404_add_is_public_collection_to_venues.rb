class AddIsPublicCollectionToVenues < ActiveRecord::Migration
  def change
    add_column :venues, :is_public_collection, :boolean
  end
end
