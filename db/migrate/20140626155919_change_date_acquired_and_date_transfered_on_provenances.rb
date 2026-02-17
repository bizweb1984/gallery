class ChangeDateAcquiredAndDateTransferedOnProvenances < ActiveRecord::Migration
  def up
    add_column :provenances, :new_date_acquired, :integer
    add_column :provenances, :new_date_transfered, :integer
    Provenance.find_each do |provenance|
      provenance.new_date_acquired = provenance.date_acquired.year if provenance.date_acquired.present?
      provenance.new_date_transfered = provenance.date_transfered.year if provenance.date_transfered.present?
      provenance.save
    end
    remove_column :provenances, :date_acquired
    remove_column :provenances, :date_transfered
    rename_column :provenances, :new_date_acquired, :date_acquired
    rename_column :provenances, :new_date_transfered, :date_transfered
  end

  def down
    rename_column :provenances, :date_transfered, :new_date_transfered
    rename_column :provenances, :date_acquired, :new_date_acquired
    add_column :provenances, :date_acquired, :date
    add_column :provenances, :date_transfered, :date
    Provenance.find_each do |provenance|
      provenance.date_acquired = "#{provenance.new_date_acquired}-01-01".to_date if provenance.new_date_acquired.present?
      provenance.date_transfered = "#{provenance.new_date_transfered}-01-01".to_date if provenance.new_date_transfered.present?
      provenance.save
    end
    remove_column :provenances, :new_date_acquired
    remove_column :provenances, :new_date_transfered
  end
end
