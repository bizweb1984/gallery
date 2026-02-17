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

require 'test_helper'

class ContactTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
