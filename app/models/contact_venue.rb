# == Schema Information
#
# Table name: contact_venues
#
#  id         :integer          not null, primary key
#  contact_id :integer          not null
#  venue_id   :integer          not null
#

class ContactVenue < ActiveRecord::Base
  belongs_to :contact
  belongs_to :venue
end
