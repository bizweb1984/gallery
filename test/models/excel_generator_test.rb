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
#

require 'test_helper'

class ExcelGeneratorTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
