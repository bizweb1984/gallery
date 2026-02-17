# == Schema Information
#
# Table name: provenances
#
#  id              :integer          not null, primary key
#  work_id         :integer
#  edition_id      :integer
#  created_at      :datetime
#  updated_at      :datetime
#  contact_id      :integer
#  credit_line     :text
#  private_note    :text
#  position        :integer
#  is_owner        :boolean          default(FALSE)
#  venue_id        :integer
#  date_acquired   :date
#  date_transfered :date
#  is_public       :boolean          default(FALSE)
#

class Provenance < ActiveRecord::Base
  belongs_to :work
  belongs_to :contact
  belongs_to :edition
  belongs_to :venue

  has_one :note, as: :notable

  has_many :attachments, as: :attachable

  accepts_nested_attributes_for :note

  validate :note, presence: true
  validate :work, presence: true
  validate :check_contact_or_venue
  validate :check_date_transfered

  scope :is_public, -> { where(is_public: true) }

  acts_as_list scope: :work_id
  attr_accessor :note_content

  def self.api(params)
    if params[:begin]
      offset_begin = params[:begin].to_i
      if params[:end]
        distance = params[:end].to_i - offset_begin
        provenances = offset(offset_begin).limit(distance)
      else
        provenances = offset(offset_begin)
      end
    else
      provenances = where(1)
    end

    if params[:search]
      provenances = provenances.where("#{params[:column]} LIKE ?", "%#{params[:search]}%")
    end

    provenances
  end

  def check_date_transfered
    if date_transfered.present?
      if date_acquired.present?
        if date_transfered <= date_acquired
          errors.add('transfer_date', 'should be later than acquire date')
        end
      end
    end
  end

  def check_contact_or_venue
    if contact_id.blank? && venue_id.blank?
      errors.add('contact_or_venue', "can't be blank")
    end
  end
end
