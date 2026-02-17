class AddCreditLineAndPrivateNoteToProvenances < ActiveRecord::Migration
  def change
    add_column :provenances, :credit_line, :text
    add_column :provenances, :private_note, :text
  end
end
