# == Schema Information
#
# Table name: venues
#
#  id                   :integer          not null, primary key
#  venue_name           :string(255)
#  created_at           :datetime
#  updated_at           :datetime
#  parent_id            :integer
#  contact_id           :integer
#  is_public_collection :boolean
#  default_photo_id     :integer
#  is_closed            :boolean          default(FALSE)
#

class Venue < ActiveRecord::Base
  belongs_to :default_photo, class_name: 'Photo', foreign_key: :default_photo_id
  belongs_to :original, class_name: 'Venue', foreign_key: :parent_id

  has_one :address, as: :addressable, dependent: :destroy
  has_one :note, as: :notable, dependent: :destroy

  has_many :alias, class_name: 'Venue', foreign_key: :parent_id, dependent: :nullify
  has_many :bibliographies, dependent: :nullify
  has_many :exhibitions, dependent: :nullify
  has_many :history_changes, -> { where(history_type: 'Venue') },
           foreign_key: :history_id, dependent: :destroy
  has_many :photos, as: :photoable, dependent: :destroy
  has_many :provenances, dependent: :nullify
  has_many :works, through: :provenances
  has_many :contact_venues, inverse_of: :venue
  has_many :contacts, through: :contact_venues
  accepts_nested_attributes_for :address
  accepts_nested_attributes_for :note
  accepts_nested_attributes_for :contacts

  # validate :address, presence: true
  validate :note, presence: true
  validates :venue_name, presence: true

  scoped_search on: [:venue_name]

  attr_writer :contact_id
  alias_attribute :title, :venue_name

  def owns_currently_provenances
    provenances.where(is_owner: true)
  end

  def ex_owner_provenances
    provenances.where(is_owner: false)
  end

  def cover_photo
    default_photo || (photos.first if photos.any?)
  end

  def clear_to_delete?
    provenances.blank? && exhibitions.blank?
  end

  class << self
    def original_venues
      where(parent_id: nil).pluck(:venue_name, :id)
    end

    def search_venue(term)
      return where('venue_name like ?', "%#{term}%") if term[0] != '~'
      term[0] = ''
      where('venue_name = ?', term)
    end

    def public_collections
      where(is_public_collection: true).order('venue_name asc')
    end

    def museum_collection_list_order
      return_data = public_collections
                        .sort_by { |u| u.venue_name.upcase.remove('THE ').delete(" .,`'([")[0] }
                        .group_by { |u| u.venue_name.upcase.remove('THE ').delete(" .,`'([")[0] }
      numeric_key_data = return_data.values_at('0', '1', '2', '3', '4', '5', '6', '7', '8', '9').flatten.compact
      return_data.delete_if { |key, _value| (0..9).map(&:to_s).include?(key) }
      return_data = { '0-9' => numeric_key_data }.merge(return_data) if numeric_key_data.any?

      return_data_slice_size = (return_data.count.to_f / 2).ceil
      if return_data_slice_size > 0
        return_data.each_slice(return_data_slice_size).to_a
      else
        return_data.to_a
      end
    end

    def search_public(term)
      select('distinct venues.*')
        .joins(:works).joins(:address)
        .where('venues.venue_name LIKE :term OR works.title LIKE :term OR addresses.city LIKE :term OR addresses.state LIKE :term', term: "%#{term}%")
    end

    def museum_collection_list
      return_data = public_collections
                    .sort_by { |u| u.venue_name.upcase.remove('THE ').delete(" .,`'([")[0] }
                    .group_by { |u| u.venue_name.upcase.remove('THE ').delete(" .,`'([")[0] }
      numeric_key_data = return_data.values_at('0', '1', '2', '3', '4', '5', '6', '7', '8', '9').flatten.compact
      return_data.delete_if { |key, _value| (0..9).map(&:to_s).include?(key) }
      return_data = { '0-9' => numeric_key_data }.merge(return_data) if numeric_key_data.any?

      return_data_slice_size = (return_data.count.to_f / 2).ceil
      if return_data_slice_size > 0
        return_data.each_slice(return_data_slice_size).to_a
      else
        return_data.to_a
      end
    end
  end
end
