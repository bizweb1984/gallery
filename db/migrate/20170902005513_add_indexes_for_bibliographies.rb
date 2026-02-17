class AddIndexesForBibliographies < ActiveRecord::Migration
  def change
    add_index :bibliographies, :author_id
    add_index :bibliographies, :venue_id
    add_index :notes, [:notable_id, :notable_type]
    add_index :notes, :notable_id
  end
end
