# == Schema Information
#
# Table name: bibliography_types
#
#  id                :integer          not null, primary key
#  bibliography_type :string(255)
#  created_at        :datetime
#  updated_at        :datetime
#

class BibliographyType < ActiveRecord::Base
  module TypeId
    BOOK_PRINT              = 1
    AUCTION_CATALOGUE       = 2
    PHD_DISSERTATION_PRINT  = 3
    JOURNAL_PRINT           = 4
    MAGAZINE_PRINT          = 5
    MAGAZINE_WEB            = 6
    NEWSPAPER_PRINT         = 7
    NEWSPAPER_WEB           = 8
    LECTURE                 = 9
    DICTIONARY_PRINT        = 10
    OTHER_MEDIA             = 11
    VIDEO                   = 12
    WEBSITE                 = 13
    EXHIBITION_CATALOGUE    = 14
  end

  has_many :bibliographies

  validates :bibliography_type, :presence => true

  def self.api(params)

    if params[:begin]
      offset_begin = (params[:begin].to_i - 1)
      offset_begin = (offset_begin < 0) ? 0 : offset_begin
      if params[:end]
        distance = params[:end].to_i - offset_begin
        bibliography_types = offset(offset_begin).limit(distance)
      else
        bibliography_types = offset(offset_begin)
      end
    else
      bibliography_types = where(1)
    end

    if params[:search]
      bibliography_types = bibliography_types.where("#{params[:column]} LIKE ?", "%#{params[:search]}%")
    end

    return bibliography_types
  end
end
