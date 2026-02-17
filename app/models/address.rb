# == Schema Information
#
# Table name: addresses
#
#  id               :integer          not null, primary key
#  street           :string(255)
#  street2          :string(255)
#  city             :string(255)
#  state            :string(255)
#  postal_code      :string(255)
#  country          :string(255)
#  created_at       :datetime
#  updated_at       :datetime
#  addressable_id   :integer
#  addressable_type :string(255)
#

class Address < ActiveRecord::Base
  belongs_to :addressable, polymorphic: true
  has_many :attachments, as: :attachable

  # validates :street, presence: true
  # validates :city, presence: true
  # validates :state, presence: true

  attr_writer :contact_id

  def city_state_country
    output = []
    output << city if city.present?
    output << state if state.present?
    output << country if country.present?
    output.join(', ')
  end
end
