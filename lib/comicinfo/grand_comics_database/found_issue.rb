require 'nokogiri'
require_relative 'credit'
require_relative 'key_date'
require_relative 'series_name'

module ComicInfo
  class GrandComicsDatabase
    # A Grand Comics Database issue, as a ComicInfo::Issue.
    #
    # Credits, characters, genres and the summary come from the issue's comic stories; the cover artist
    # is whoever pencilled its cover.
    #
    # The issue is built from ComicInfo XML with only the fields the GCD knows, so
    # ComicInfo::Issue#with_blanks_filled_from keeps what a comic already has.
    class FoundIssue
      COMIC_STORY = 'comic story'.freeze
      COVER       = 'cover'.freeze

      # - id: the GCD's ID for the issue, for its page on the GCD's site
      # - issue: the GCD's issue detail
      def initialize id:, issue:
        @id    = id
        @issue = issue
      end

      def to_issue
        characters = everyone(stories.map { it[:characters] })
        # Genres are separated by semicolons, as credits are, such as "fantasy; science fiction"
        genres     = Credit.new(stories.first&.dig(:genre)).names

        ComicInfo.load(xml)
                 .with_characters(characters)
                 .with_genres(genres)
      end

      private

      # ComicInfo XML with every field the GCD knows, by element name
      def xml
        document = Nokogiri::XML::Document.new
        root     = document.create_element 'ComicInfo'

        fields.each { |element, value| root.add_child document.create_element(element, value.to_s) }
        document.root = root

        document.to_xml
      end

      def fields
        key_date = KeyDate.new @issue[:key_date]

        {
          'Colorist'    => credited(stories, :colors),
          'CoverArtist' => credited(covers, :pencils),
          'Editor'      => credited(stories, :editing),
          'Inker'       => credited(stories, :inks),
          'Letterer'    => credited(stories, :letters),
          'Month'       => key_date.month,
          'Number'      => present(@issue[:number]),
          'Penciller'   => credited(stories, :pencils),
          'Publisher'   => present(@issue[:indicia_publisher]),
          'Series'      => present(SeriesName.new(@issue[:series_name]).name),
          'Summary'     => synopses,
          'Title'       => title,
          'Web'         => "https://www.comics.org/issue/#{@id}/",
          'Writer'      => credited(stories, :script),
          'Year'        => key_date.year
        }.compact
      end

      def covers  = stories_of_type COVER
      def stories = stories_of_type COMIC_STORY

      def stories_of_type(type) = @issue[:story_set].to_a.select { it[:type] == type }

      # Everyone the stories credit in field, each once, joined with commas; nil when no one is
      def credited stories, field
        credits = stories.map { it[field] }
        people  = everyone credits

        people.join ', ' unless people.empty?
      end

      # Everyone the credit strings name, each once, in order
      def everyone(credits) = credits.flat_map { Credit.new(it).names }.uniq

      # The comic stories' synopses, joined, or nil when none has one
      def synopses = present(stories.filter_map { present it[:synopsis] }.join(' '))

      # The issue's own title, or its first titled story's: most issues have none of their own
      def title = present(@issue[:title]) || stories.lazy.filter_map { present it[:title] }.first

      # The text, trimmed, or nil when it's blank
      def present text
        trimmed = text.to_s.strip

        trimmed unless trimmed.empty?
      end
    end
  end
end
