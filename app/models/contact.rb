# == Schema Information
#
# Table name: contacts
#
#  id               :integer          not null, primary key
#  honorific        :string(255)
#  first_name       :string(255)
#  last_name        :string(255)
#  title            :string(255)
#  company          :string(255)
#  phone            :string(255)
#  fax              :string(255)
#  website          :string(255)
#  social           :string(255)
#  email            :string(255)
#  created_at       :datetime
#  updated_at       :datetime
#  contact_type_id  :integer
#  date_added       :date
#  date_last_edited :date
#

class Contact < ActiveRecord::Base
  belongs_to :contact_type

  has_one :note, as: :notable
  has_one :address, as: :addressable
  has_one :exhibition
  has_one :publisher

  accepts_nested_attributes_for :note
  accepts_nested_attributes_for :address
  validate :note, presence: true

  validates :first_name, presence: true

  has_many :provenances
  has_many :works, through: :provenances

  has_many :editions, through: :provenances
  has_many :edition_works, through: :editions, source: :work

  has_many :attachments, as: :attachable
  has_many :history_changes, -> { where(history_type: 'Contact') }, foreign_key: :history_id
  has_many :bibliographies, foreign_key: :author_id
  has_many :archival_photos
  has_many :contact_venues
  has_many :venues, through: :contact_venues
  has_many :venue_bibliographies, through: :venues, source: :bibliographies
  has_many :publisher_bibliographies, through: :publisher, source: :bibliographies

  attr_writer :note_content, :venue_name, :contact_type_name

  scoped_search on: [:first_name, :last_name, :company, :email]

  before_save :set_url_with_protocol

  def full_name
    "#{honorific} #{first_name} #{last_name}"
  end

  def name_only
    "#{first_name} #{last_name}"
  end

  def owns_currently_provenances
    provenances.joins(:work).order('works.cr_number desc').where(is_owner: true)
  end

  def ex_owner_provenances
    provenances.joins(:work).order('works.cr_number desc').where(is_owner: false)
  end

  class << self
    def api(params)
      if params[:begin]
        offset_begin = params[:begin].to_i
        if params[:end]
          distance = params[:end].to_i - offset_begin
          contacts = offset(offset_begin).limit(distance)
        else
          contacts = offset(offset_begin)
        end
      else
        contacts = where(1)
      end

      if params[:search]
        contacts = contacts.where("#{params[:column]} LIKE ?", "%#{params[:search]}%")
      end

      contacts
    end

    def advanced_search(query, order)
      if order.present?
        contacts = includes(:address).order(order)
      else
        contacts = includes(:address).order('contacts.last_name DESC')
      end

      if query
        contacts = contacts.where('first_name like ?', "%#{query[:first_name]}%") if query[:first_name].present?
        contacts = contacts.where('last_name like ?', "%#{query[:last_name]}%") if query[:last_name].present?
        contacts = contacts.where('title like ?', "%#{query[:title]}%") if query[:title].present?
        contacts = contacts.where('company like ?', "%#{query[:company]}%") if query[:company].present?
        contacts = contacts.where('email like ?', "%#{query[:email]}%") if query[:email].present?
      end

      contacts
    end

    def search_contact(term)
      where(["first_name like ? or last_name like ? or concat(first_name, ' ', last_name) like ?", "%#{term}%", "%#{term}%", "%#{term}%"]).order("last_name DESC").limit(10).all
    end

    def new_for_venue(contact_params)
      new(contact_params[:contact])
    end
  end

  rails_admin do
    # Found associations:
    configure :note, :has_one_association
    configure :address, :has_one_association
    configure :attachments, :has_many_association
    configure :provenances do
      hide
    end
    configure :works do
      hide
    end
    configure :editions do
      hide
    end
    configure :edition_works do
      hide
    end
  end

  private

  def set_url_with_protocol
    self.website = /^http/.match(website) ? website : "http://#{website}" if website.present?
  end
end
