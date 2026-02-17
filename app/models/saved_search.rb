# == Schema Information
#
# Table name: saved_searches
#
#  id                :integer          not null, primary key
#  saved_search      :text
#  saved_search_type :integer
#  created_at        :datetime
#  updated_at        :datetime
#  title             :string(255)
#

class SavedSearch < ActiveRecord::Base
  serialize :saved_search, Hash
  enum saved_search_type: [:works, :exhibitions, :bibliographies, :contacts, :work_recordsets, :exhibition_recordsets, :bibliography_recordsets]
  has_many :excel_generators

  def self.save_advanced_search(params, saved_search_type)
    if params[:saved_search_id]
      saved_search = find(params[:saved_search_id])
      saved_search.update_attributes(saved_search: params.reject { |_k, v| v.blank? }.except(:save_search, :saved_search_id).to_hash,
                                     title: params[:search_title])
    else
      create(saved_search: params.reject { |_k, v| v.blank? }.except(:save_search).to_hash,
             saved_search_type: saved_search_type, title: params[:search_title])
    end
  end

  def self.update_recordset(params)
    saved_recordset = find(params[:set_id])

    if params[:set_title].present?
      if work_recordsets.where.not(id: saved_recordset).find_by_title(params[:set_title].tr('+', ' ')).present?
        return false
      else
        saved_recordset.title = params[:set_title]
        saved_recordset.saved_search.merge('set_title' => params[:set_title])
        saved_recordset.saved_search['ids'] = params[:ids]
        return saved_recordset.save
      end
    else
      if params[:ids].present?
        saved_recordset.saved_search['ids'] |= params[:ids]
        return saved_recordset.save
      else
        return false
      end
    end
  end

  def sanitized_title
    title.gsub(/[^0-9A-Z]/i, '_')
  end
end
