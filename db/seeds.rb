# This file should contain all the record creation needed to seed the database with its default values.
# The data can then be loaded with the rake db:seed (or created alongside the db with db:setup).
#
# Examples:
#
#   cities = City.create([{ name: 'Chicago' }, { name: 'Copenhagen' }])
#   Mayor.create(name: 'Emanuel', city: cities.first)

# Medium Type
["Oil on Canvas", "Oil on Board", "Ink on Paper"].each do |medium_type|
  MediumType.find_or_create_by(:medium_type => medium_type)
  puts "Creating medium: #{medium_type}"
end

["Painting", "Drawing", "Lithograph", "Mural"].each do |media_type|
  MediaType.find_or_create_by(:media_type => media_type)
  puts "Creating category: #{media_type}"
end

["Book (Print)", "Auction Catalogue", "PhD Dissertation (Print)", "Journal (Print)",
  "Magazine (Print)", "Magazine (Web)", "Newspaper (Print)", "Newspaper (Web)",
  "Lecture", "Dictionary (Print)", "Other Media", "Video", "Website", "Exhibition Catalogue"].each do |bibliography_type|
  BibliographyType.find_or_create_by(:bibliography_type => bibliography_type)
  puts "Creating bibliography type: #{bibliography_type}"
end

["Provenance Owner", "Venue Contact", "Author", "Speaker", "Performer", "Photographer"].each do |contact_type|
  ContactType.find_or_create_by(:contact_type => contact_type)
  puts "Creating contact type: #{contact_type}"
end

["admin", "superadmin", "reference_user", "visitor", "bibliography_editor"].each do |role_type|
  Role.find_or_create_by(:name => role_type)
  puts "Creating role type: #{role_type}"
end

["home_introduction", "home_catalogue_raisonne", "home_life", "home_current"].each do |content_text|
  title = content_text.titleize.split(" ")[1..-1].join(" ")
  ContentText.find_or_create_by(:title => title, :content => "Lorem ipsum dolor sit amet, consectetuer adipiscing elit, sed diam nonummy nibh euismod tincidunt ut laoreet dolore magna aliquam erat volutpat. Ut wisi enim ad minim veniam, quis nostrud exerci tation ullamcorper suscipit lobortis nisl ut aliquip ex ea commodo consequat. Duis autem vel eum iriure dolor in hendrerit in vulputate velit esse molestie consequat ", :page_type => content_text)
  puts "Creating content text home page: #{content_text}"
end

["catalogue_raisonne_introduction"].each do |content_text|
  title = content_text.titleize.split(" ")[2..-1].join(" ")
  ContentText.find_or_create_by(:title => title, :content => "Lorem ipsum dolor sit amet, consectetuer adipiscing elit, sed diam nonummy nibh euismod tincidunt ut laoreet dolore magna aliquam erat volutpat. Ut wisi enim ad minim veniam, quis nostrud exerci tation ullamcorper suscipit lobortis nisl ut aliquip ex ea commodo consequat. Duis autem vel eum iriure dolor in hendrerit in vulputate velit esse molestie consequat ", :page_type => content_text)
  puts "Creating content text catalogue raisonne page: #{content_text}"
end


["Early", "Murals", "Abstract", "Figurative", "Representational"].each do |tag|
  ActsAsTaggableOn::Tag.find_or_create_by(:name => tag)
  puts "Creating tag: #{tag}"
end