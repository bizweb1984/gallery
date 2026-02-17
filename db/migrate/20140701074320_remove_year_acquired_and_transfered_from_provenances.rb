class RemoveYearAcquiredAndTransferedFromProvenances < ActiveRecord::Migration
  def change
    remove_column :provenances, :year_acquired
    remove_column :provenances, :year_transfered
  end
end
