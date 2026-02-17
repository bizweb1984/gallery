class AddIndexes < ActiveRecord::Migration
  def change
    add_index :addresses, [:addressable_id, :addressable_type]
    add_index :archival_photo_works, :work_id
    add_index :archival_photo_works, :archival_photo_id
    add_index :archival_photos, :contact_id
    add_index :archives, :contact_id
    add_index :archives, :archive_type_id
    add_index :archives, :media_type_id
    add_index :archives, :medium_type_id
    add_index :bibliographies, :work_id
    add_index :bibliographies, :entity_id
    add_index :bibliographies, :excerpt_id
    add_index :bibliographies, :bibliography_type_id
    add_index :bibliography_works, :work_id
    add_index :bibliography_works, :bibliography_id
    add_index :contacts, :contact_type_id
    add_index :contacts_contact_categories, :contact_id
    add_index :contacts_contact_categories, :contact_category_id
    add_index :editions, :work_id
    add_index :editions, :publisher_id
    add_index :exhibition_works, :exhibition_id
    add_index :exhibition_works, :work_id
    add_index :exhibitions, :excerpt_id
    add_index :exhibitions, :venue_id
    add_index :exhibitions, :cover_image_id
    add_index :exhibitions, :contact_id
    add_index :history_changes, :user_id
    add_index :history_changes, [:history_id, :history_type]
    add_index :inventories, :user_id
    add_index :inventories, :inventory_location_id
    add_index :inventories, [:inventoriable_id, :inventoriable_type]
    add_index :provenances, :work_id
    add_index :provenances, :edition_id
    add_index :provenances, :contact_id
    add_index :provenances, :venue_id
    add_index :publishers, :contact_id
    add_index :slideshows, [:sourceable_id, :sourceable_type]
    add_index :venues, :contact_id
    add_index :venues, :default_photo_id
    add_index :work_suggestions, :user_id
    add_index :work_suggestions, :work_id
    add_index :works, :media_type_id
    add_index :works, :excerpt_id
    add_index :works, :medium_type_id
  end
end
