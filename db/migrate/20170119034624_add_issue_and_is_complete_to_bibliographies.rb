class AddIssueAndIsCompleteToBibliographies < ActiveRecord::Migration
  def change
    add_column :bibliographies, :issue, :boolean, default: false
    add_column :bibliographies, :note_issue, :text
    add_column :bibliographies, :is_complete, :boolean, default: false
  end
end
