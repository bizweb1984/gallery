# encoding: UTF-8
# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# Note that this schema.rb definition is the authoritative source for your
# database schema. If you need to create the application database on another
# system, you should be using db:schema:load, not running all the migrations
# from scratch. The latter is a flawed and unsustainable approach (the more migrations
# you'll amass, the slower it'll run and the greater likelihood for issues).
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema.define(version: 20180723171408) do

  create_table "addresses", force: true do |t|
    t.string   "street"
    t.string   "street2"
    t.string   "city"
    t.string   "state"
    t.string   "postal_code"
    t.string   "country"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "addressable_id"
    t.string   "addressable_type"
  end

  add_index "addresses", ["addressable_id", "addressable_type"], name: "index_addresses_on_addressable_id_and_addressable_type", using: :btree

  create_table "archival_photo_works", force: true do |t|
    t.integer  "work_id"
    t.integer  "archival_photo_id"
    t.integer  "position"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  add_index "archival_photo_works", ["archival_photo_id"], name: "index_archival_photo_works_on_archival_photo_id", using: :btree
  add_index "archival_photo_works", ["work_id"], name: "index_archival_photo_works_on_work_id", using: :btree

  create_table "archival_photos", force: true do |t|
    t.string   "title"
    t.string   "location"
    t.integer  "date_taken"
    t.integer  "contact_id"
    t.text     "subject"
    t.string   "negative_id"
    t.string   "storage_location"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.boolean  "permission_for_use", default: false
  end

  add_index "archival_photos", ["contact_id"], name: "index_archival_photos_on_contact_id", using: :btree

  create_table "archive_types", force: true do |t|
    t.string   "archive_type"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "archives", force: true do |t|
    t.string   "title"
    t.date     "item_date"
    t.integer  "contact_id"
    t.string   "credit_line"
    t.string   "source"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "archive_type_id"
    t.integer  "media_type_id"
    t.integer  "medium_type_id"
  end

  add_index "archives", ["archive_type_id"], name: "index_archives_on_archive_type_id", using: :btree
  add_index "archives", ["contact_id"], name: "index_archives_on_contact_id", using: :btree
  add_index "archives", ["media_type_id"], name: "index_archives_on_media_type_id", using: :btree
  add_index "archives", ["medium_type_id"], name: "index_archives_on_medium_type_id", using: :btree

  create_table "attachments", force: true do |t|
    t.string   "file_name"
    t.string   "attachable_type"
    t.integer  "attachable_id"
    t.string   "attachment_type"
    t.string   "file_number"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.boolean  "is_viewable",     default: false
  end

  add_index "attachments", ["attachable_id", "attachable_type"], name: "index_attachments_on_attachable_id_and_attachable_type", using: :btree
  add_index "attachments", ["attachable_type", "attachable_id"], name: "index_attachments_on_attachable_type_and_attachable_id", using: :btree

  create_table "backups", force: true do |t|
    t.datetime "backup_time"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string   "file"
  end

  create_table "bibliographies", force: true do |t|
    t.integer  "work_id"
    t.integer  "entity_id"
    t.string   "bibliography"
    t.integer  "type_id"
    t.integer  "author_id"
    t.date     "publish_date"
    t.string   "volume"
    t.string   "part"
    t.string   "edition"
    t.string   "pages"
    t.integer  "excerpt_id"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "bibliography_type_id"
    t.string   "reference_number"
    t.boolean  "owned"
    t.boolean  "in_out"
    t.date     "sort_date"
    t.text     "virtual_entry"
    t.integer  "venue_id"
    t.text     "comment"
    t.text     "verbose_entry"
    t.boolean  "is_process_verbose_entry", default: true
    t.text     "short_entry"
    t.boolean  "is_bibliography_work",     default: false
    t.boolean  "is_important",             default: false
    t.boolean  "issue",                    default: false
    t.text     "note_issue"
    t.boolean  "is_complete",              default: false
    t.boolean  "is_hidden",                default: false
  end

  add_index "bibliographies", ["author_id"], name: "index_bibliographies_on_author_id", using: :btree
  add_index "bibliographies", ["bibliography_type_id"], name: "index_bibliographies_on_bibliography_type_id", using: :btree
  add_index "bibliographies", ["entity_id"], name: "index_bibliographies_on_entity_id", using: :btree
  add_index "bibliographies", ["excerpt_id"], name: "index_bibliographies_on_excerpt_id", using: :btree
  add_index "bibliographies", ["venue_id"], name: "index_bibliographies_on_venue_id", using: :btree
  add_index "bibliographies", ["work_id"], name: "index_bibliographies_on_work_id", using: :btree

  create_table "bibliography_types", force: true do |t|
    t.string   "bibliography_type"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "bibliography_works", force: true do |t|
    t.integer  "work_id"
    t.integer  "bibliography_id"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "position"
  end

  add_index "bibliography_works", ["bibliography_id"], name: "index_bibliography_works_on_bibliography_id", using: :btree
  add_index "bibliography_works", ["work_id"], name: "index_bibliography_works_on_work_id", using: :btree

  create_table "contact_categories", force: true do |t|
    t.string   "contact_category"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "contact_types", force: true do |t|
    t.string   "contact_type"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "contact_venues", force: true do |t|
    t.integer "contact_id", null: false
    t.integer "venue_id",   null: false
  end

  add_index "contact_venues", ["contact_id", "venue_id"], name: "index_contact_venues_on_contact_id_and_venue_id", using: :btree

  create_table "contacts", force: true do |t|
    t.string   "honorific"
    t.string   "first_name"
    t.string   "last_name"
    t.string   "title"
    t.string   "company"
    t.string   "phone"
    t.string   "fax"
    t.string   "website"
    t.string   "social"
    t.string   "email"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "contact_type_id"
    t.date     "date_added"
    t.date     "date_last_edited"
  end

  add_index "contacts", ["contact_type_id"], name: "index_contacts_on_contact_type_id", using: :btree

  create_table "contacts_contact_categories", force: true do |t|
    t.integer  "contact_id"
    t.integer  "contact_category_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  add_index "contacts_contact_categories", ["contact_category_id"], name: "index_contacts_contact_categories_on_contact_category_id", using: :btree
  add_index "contacts_contact_categories", ["contact_id"], name: "index_contacts_contact_categories_on_contact_id", using: :btree

  create_table "content_texts", force: true do |t|
    t.string   "title"
    t.text     "content"
    t.string   "page_type"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "editions", force: true do |t|
    t.integer  "work_id"
    t.integer  "owner_id"
    t.integer  "edition_number"
    t.integer  "editions"
    t.integer  "publisher_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  add_index "editions", ["publisher_id"], name: "index_editions_on_publisher_id", using: :btree
  add_index "editions", ["work_id"], name: "index_editions_on_work_id", using: :btree

  create_table "excel_generators", force: true do |t|
    t.integer  "status",            default: 0
    t.text     "processed_columns"
    t.string   "file"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "saved_search_id"
  end

  create_table "excerpts", force: true do |t|
    t.text     "excerpt"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "exhibition_works", force: true do |t|
    t.integer  "exhibition_id"
    t.integer  "work_id"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "position"
  end

  add_index "exhibition_works", ["exhibition_id"], name: "index_exhibition_works_on_exhibition_id", using: :btree
  add_index "exhibition_works", ["work_id"], name: "index_exhibition_works_on_work_id", using: :btree

  create_table "exhibitions", force: true do |t|
    t.string   "exhibition_title"
    t.text     "description"
    t.integer  "excerpt_id"
    t.boolean  "group_show"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "venue_id"
    t.date     "opening_date"
    t.date     "closing_date"
    t.integer  "cover_image_id"
    t.integer  "parent_id"
    t.boolean  "is_exhibition_work",     default: false
    t.string   "exhibition_date_string"
    t.boolean  "is_hidden",              default: false
    t.integer  "contact_id"
  end

  add_index "exhibitions", ["closing_date"], name: "index_exhibitions_on_closing_date", using: :btree
  add_index "exhibitions", ["contact_id"], name: "index_exhibitions_on_contact_id", using: :btree
  add_index "exhibitions", ["cover_image_id"], name: "index_exhibitions_on_cover_image_id", using: :btree
  add_index "exhibitions", ["excerpt_id"], name: "index_exhibitions_on_excerpt_id", using: :btree
  add_index "exhibitions", ["opening_date"], name: "index_exhibitions_on_opening_date", using: :btree
  add_index "exhibitions", ["venue_id"], name: "index_exhibitions_on_venue_id", using: :btree

  create_table "global_settings", force: true do |t|
    t.string   "name"
    t.string   "title"
    t.text     "value"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "history_changes", force: true do |t|
    t.integer  "user_id"
    t.integer  "history_id"
    t.text     "content"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string   "history_type"
  end

  add_index "history_changes", ["history_id", "history_type"], name: "index_history_changes_on_history_id_and_history_type", using: :btree
  add_index "history_changes", ["user_id"], name: "index_history_changes_on_user_id", using: :btree

  create_table "inventories", force: true do |t|
    t.datetime "inventory_timestamp"
    t.integer  "user_id"
    t.integer  "inventory_location_id"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "inventoriable_id"
    t.string   "inventoriable_type"
  end

  add_index "inventories", ["inventoriable_id", "inventoriable_type"], name: "index_inventories_on_inventoriable_id_and_inventoriable_type", using: :btree
  add_index "inventories", ["inventory_location_id"], name: "index_inventories_on_inventory_location_id", using: :btree
  add_index "inventories", ["user_id"], name: "index_inventories_on_user_id", using: :btree

  create_table "inventory_locations", force: true do |t|
    t.string   "name"
    t.string   "description"
    t.datetime "last_inventoried"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "media_types", force: true do |t|
    t.string   "media_type"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "medium_types", force: true do |t|
    t.string   "medium_type"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "notes", force: true do |t|
    t.text     "note"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "notable_id"
    t.string   "notable_type"
  end

  add_index "notes", ["notable_id", "notable_type"], name: "index_notes_on_notable_id_and_notable_type", using: :btree
  add_index "notes", ["notable_id"], name: "index_notes_on_notable_id", using: :btree

  create_table "original_verbose_entries", force: true do |t|
    t.integer  "bibliography_id"
    t.text     "entry"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "photos", force: true do |t|
    t.string   "photo"
    t.string   "photoable_type"
    t.integer  "photoable_id"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.boolean  "is_viewable",      default: false
    t.integer  "position"
    t.boolean  "is_zoom_on",       default: true
    t.boolean  "is_default",       default: false
    t.boolean  "is_locked",        default: true
    t.string   "zoom_tile_source"
    t.integer  "thumb_position",   default: 0,     null: false
  end

  add_index "photos", ["photoable_id", "photoable_type"], name: "index_photos_on_photoable_id_and_photoable_type", using: :btree
  add_index "photos", ["photoable_type", "photoable_id"], name: "index_photos_on_photoable_type_and_photoable_id", using: :btree

  create_table "provenances", force: true do |t|
    t.integer  "work_id"
    t.integer  "edition_id"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "contact_id"
    t.text     "credit_line"
    t.text     "private_note"
    t.integer  "position"
    t.boolean  "is_owner",        default: false
    t.integer  "venue_id"
    t.date     "date_acquired"
    t.date     "date_transfered"
    t.boolean  "is_public",       default: false
  end

  add_index "provenances", ["contact_id"], name: "index_provenances_on_contact_id", using: :btree
  add_index "provenances", ["edition_id"], name: "index_provenances_on_edition_id", using: :btree
  add_index "provenances", ["venue_id"], name: "index_provenances_on_venue_id", using: :btree
  add_index "provenances", ["work_id"], name: "index_provenances_on_work_id", using: :btree

  create_table "publishers", force: true do |t|
    t.string   "publisher_name"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "contact_id"
  end

  add_index "publishers", ["contact_id"], name: "index_publishers_on_contact_id", using: :btree

  create_table "rails_admin_histories", force: true do |t|
    t.text     "message"
    t.string   "username"
    t.integer  "item"
    t.string   "table"
    t.integer  "month",      limit: 2
    t.integer  "year",       limit: 8
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  add_index "rails_admin_histories", ["item", "table", "month", "year"], name: "index_rails_admin_histories", using: :btree

  create_table "redactor_assets", force: true do |t|
    t.string   "data_file_name",               null: false
    t.string   "data_content_type"
    t.integer  "data_file_size"
    t.integer  "assetable_id"
    t.string   "assetable_type",    limit: 30
    t.string   "type",              limit: 30
    t.integer  "width"
    t.integer  "height"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  add_index "redactor_assets", ["assetable_type", "assetable_id"], name: "idx_redactor_assetable", using: :btree
  add_index "redactor_assets", ["assetable_type", "type", "assetable_id"], name: "idx_redactor_assetable_type", using: :btree

  create_table "roles", force: true do |t|
    t.string   "name"
    t.integer  "resource_id"
    t.string   "resource_type"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  add_index "roles", ["name", "resource_type", "resource_id"], name: "index_roles_on_name_and_resource_type_and_resource_id", using: :btree
  add_index "roles", ["name"], name: "index_roles_on_name", using: :btree

  create_table "saved_searches", force: true do |t|
    t.text     "saved_search"
    t.integer  "saved_search_type"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string   "title"
  end

  create_table "sessions", force: true do |t|
    t.string   "session_id", null: false
    t.text     "data"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  add_index "sessions", ["session_id"], name: "index_sessions_on_session_id", unique: true, using: :btree
  add_index "sessions", ["updated_at"], name: "index_sessions_on_updated_at", using: :btree

  create_table "slideshows", force: true do |t|
    t.string   "caption"
    t.integer  "sourceable_id"
    t.integer  "position"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "place",                     default: 0
    t.integer  "delay_time"
    t.integer  "transition_time"
    t.string   "sourceable_type"
    t.integer  "width",           limit: 1, default: 1
    t.integer  "height",          limit: 1, default: 1
    t.integer  "data_row",        limit: 1, default: 1
    t.integer  "data_col",        limit: 1, default: 1
  end

  add_index "slideshows", ["sourceable_id", "sourceable_type"], name: "index_slideshows_on_sourceable_id_and_sourceable_type", using: :btree

  create_table "taggings", force: true do |t|
    t.integer  "tag_id"
    t.integer  "taggable_id"
    t.string   "taggable_type"
    t.integer  "tagger_id"
    t.string   "tagger_type"
    t.string   "context",       limit: 128
    t.datetime "created_at"
  end

  add_index "taggings", ["tag_id", "taggable_id", "taggable_type", "context", "tagger_id", "tagger_type"], name: "taggings_idx", unique: true, using: :btree
  add_index "taggings", ["taggable_id", "taggable_type", "context"], name: "index_taggings_on_taggable_id_and_taggable_type_and_context", using: :btree

  create_table "tags", force: true do |t|
    t.string  "name"
    t.integer "taggings_count", default: 0
  end

  add_index "tags", ["name"], name: "index_tags_on_name", unique: true, using: :btree

  create_table "users", force: true do |t|
    t.string   "email",                  default: "",    null: false
    t.string   "encrypted_password",     default: "",    null: false
    t.datetime "remember_created_at"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string   "confirmation_token"
    t.datetime "confirmed_at"
    t.datetime "confirmation_sent_at"
    t.integer  "sign_in_count",          default: 0
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.string   "current_sign_in_ip"
    t.string   "last_sign_in_ip"
    t.boolean  "newsletter",             default: false
    t.string   "reset_password_token"
    t.datetime "reset_password_sent_at"
  end

  add_index "users", ["confirmation_token"], name: "index_users_on_confirmation_token", unique: true, using: :btree
  add_index "users", ["email"], name: "index_users_on_email", unique: true, using: :btree

  create_table "users_roles", id: false, force: true do |t|
    t.integer "user_id"
    t.integer "role_id"
  end

  add_index "users_roles", ["user_id", "role_id"], name: "index_users_roles_on_user_id_and_role_id", using: :btree

  create_table "venues", force: true do |t|
    t.string   "venue_name"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "parent_id"
    t.integer  "contact_id"
    t.boolean  "is_public_collection"
    t.integer  "default_photo_id"
    t.boolean  "is_closed",            default: false
    t.string   "phone"
    t.string   "website"
  end

  add_index "venues", ["contact_id"], name: "index_venues_on_contact_id", using: :btree
  add_index "venues", ["default_photo_id"], name: "index_venues_on_default_photo_id", using: :btree

  create_table "versions", force: true do |t|
    t.string   "item_type",      null: false
    t.integer  "item_id",        null: false
    t.string   "event",          null: false
    t.string   "whodunnit"
    t.text     "object"
    t.datetime "created_at"
    t.text     "object_changes"
  end

  add_index "versions", ["item_type", "item_id"], name: "index_versions_on_item_type_and_item_id", using: :btree

  create_table "work_sort_weights", force: true do |t|
    t.integer "work_id",           null: false
    t.integer "weight",  limit: 1
  end

  create_table "work_suggestions", force: true do |t|
    t.integer  "user_id"
    t.text     "message"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "work_id"
  end

  add_index "work_suggestions", ["user_id"], name: "index_work_suggestions_on_user_id", using: :btree
  add_index "work_suggestions", ["work_id"], name: "index_work_suggestions_on_work_id", using: :btree

  create_table "works", force: true do |t|
    t.string   "title"
    t.date     "date"
    t.float    "height",              limit: 24
    t.float    "width",               limit: 24
    t.text     "dimention_notes"
    t.integer  "art_id"
    t.string   "bin"
    t.text     "signed"
    t.string   "condition"
    t.string   "estate_number"
    t.string   "mckee_number"
    t.string   "status"
    t.boolean  "is_edition"
    t.string   "inscription"
    t.string   "raisonne_number"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "media_type_id"
    t.integer  "excerpt_id"
    t.string   "last_known_location"
    t.date     "last_known_date"
    t.integer  "medium_type_id"
    t.string   "cr_number"
    t.string   "location_note"
    t.string   "gift_or_sale"
    t.boolean  "is_circa"
    t.integer  "default_photo_id"
    t.integer  "circa_begin"
    t.integer  "circa_end"
    t.text     "private_note"
    t.boolean  "is_hidden",                      default: false
    t.string   "old_cr"
    t.string   "framed"
  end

  add_index "works", ["cr_number"], name: "index_works_on_cr_number", using: :btree
  add_index "works", ["default_photo_id"], name: "index_works_on_default_photo_id", using: :btree
  add_index "works", ["excerpt_id"], name: "index_works_on_excerpt_id", using: :btree
  add_index "works", ["is_hidden"], name: "index_works_on_is_hidden", using: :btree
  add_index "works", ["media_type_id"], name: "index_works_on_media_type_id", using: :btree
  add_index "works", ["medium_type_id"], name: "index_works_on_medium_type_id", using: :btree
  add_index "works", ["title"], name: "index_works_on_title", using: :btree

  create_table "writers", id: false, force: true do |t|
    t.string "name", limit: 100
  end

end
