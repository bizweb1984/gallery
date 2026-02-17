# == Schema Information
#
# Table name: archival_photos
#
#  id                 :integer          not null, primary key
#  title              :string(255)
#  location           :string(255)
#  date_taken         :integer
#  contact_id         :integer
#  subject            :text
#  negative_id        :string(255)
#  storage_location   :string(255)
#  created_at         :datetime
#  updated_at         :datetime
#  permission_for_use :boolean          default(FALSE)
#

class ArchivalPhoto < ActiveRecord::Base
  include ActionView::Helpers::UrlHelper
  belongs_to :contact

  has_one :note, as: :notable
  has_one :photo, as: :photoable

  has_many :history_changes, -> { where(history_type: 'ArchivalPhoto') }, foreign_key: :history_id
  has_many :archival_photo_works, -> { order(:position) }
  has_many :works, through: :archival_photo_works
  has_many :slideshows, as: :sourceable

  accepts_nested_attributes_for :note
  accepts_nested_attributes_for :photo

  validates :title, presence: true

  scoped_search on: [:title, :location]

  class << self
    def for_grid(params)
      if params[:grid].present?
        if params[:grid][:f].present?
          return joins(:contact) if params[:grid][:f].key?(:"contacts.first_name")
        end
      end
      where('true')
    end

    def search_archival_photo(filter = 'title', term)
      where("#{filter} like :term", term: '%' + term + '%')
    end
  end

  def works_link
    links = ''
    if works.present?
      works.each do |work|
        links << link_to(
          work.cr_number,
          Rails.application.routes.url_helpers.edit_admin_work_path(work.id),
          target: '_blank'
        )
        links << '<br/>'
      end
    end
    links
  end
end
