require 'comicinfo'
require_relative 'grand_comics_database/version'

module ComicInfo
  # Looks up comic details in the Grand Comics Database, https://www.comics.org/
  #
  #   grand_comics_database = ComicInfo::GrandComicsDatabase.new user_agent: 'MyApp/1.0'
  #   matches               = grand_comics_database.matches issue
  #   found                 = grand_comics_database.issue matches.first
  #   updated               = issue.with_blanks_filled_from found
  #
  # The GCD's data is licensed CC BY-SA 4.0: whatever shows it credits and links to the GCD.
  # Its API needs no key.
  class GrandComicsDatabase
    BASE_URL = 'https://www.comics.org/api/'.freeze

    # - user_agent: names the app, such as "MyApp/1.0"
    # - base_url: where the API is, for testing against a server of your own
    def initialize user_agent:, base_url: BASE_URL
      @base_url   = base_url
      @user_agent = user_agent
    end

    def name     = 'Grand Comics Database'
    def home_url = 'https://www.comics.org/'

    # What the issue still needs before it can be searched for, or nil.
    #
    # The GCD matches series names by substring and lists them alphabetically, so without the year
    # the series wanted is rarely among the results.
    def missing_details issue
      return if present(issue.series) && present(issue.number) && issue.year.to_i.positive?

      'The Grand Comics Database needs a Series, a Number and a Year to search for.'
    end

    private

    # The text, trimmed, or nil when it's blank
    def present text
      trimmed = text.to_s.strip

      trimmed unless trimmed.empty?
    end
  end
end
