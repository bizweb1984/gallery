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

require 'test_helper'

class ProvenanceTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
