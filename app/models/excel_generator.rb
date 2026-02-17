# == Schema Information
#
# Table name: excel_generators
#
#  id                :integer          not null, primary key
#  status            :integer          default(0)
#  processed_columns :text
#  file              :string(255)
#  created_at        :datetime
#  updated_at        :datetime
#  saved_search_id   :integer
#

class ExcelGenerator < ActiveRecord::Base
  belongs_to :saved_search
  validates :saved_search, presence: true

  mount_uploader :file, AttachmentUploader
  enum status: [:requested, :processing, :finished, :failed, :downloaded]
  serialize :processed_columns, Array

  class << self
    def last_generator(search_id)
      if exists?(saved_search_id: search_id)
        excel_generator = where(saved_search_id: search_id).last
        excel_generator = new_with_columns(search_id) if %w(failed downloaded).include?(excel_generator.status)
      else
        excel_generator = new_with_columns(search_id)
      end
      excel_generator
    end

    def new_with_columns(search_id)
      new(processed_columns: Work.columns.map(&:name), saved_search_id: search_id)
    end
  end
end
