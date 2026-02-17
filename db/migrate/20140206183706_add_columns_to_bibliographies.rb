class AddColumnsToBibliographies < ActiveRecord::Migration
  def change
    add_column :bibliographies, :reference_number, :string
    add_column :bibliographies, :owned, :boolean
    add_column :bibliographies, :in_out, :boolean
    add_column :bibliographies, :sort_date, :date
    add_column :bibliographies, :verbose_entry, :text
  end
end
