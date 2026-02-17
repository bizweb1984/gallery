# == Schema Information
#
# Table name: content_texts
#
#  id         :integer          not null, primary key
#  title      :string(255)
#  content    :text
#  page_type  :string(255)
#  created_at :datetime
#  updated_at :datetime
#

class ContentText < ActiveRecord::Base
end
