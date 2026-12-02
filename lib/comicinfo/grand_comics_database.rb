require 'comicinfo'
require 'uri'
require_relative 'grand_comics_database/client'
require_relative 'grand_comics_database/errors'
require_relative 'grand_comics_database/found_issue'
require_relative 'grand_comics_database/series_name'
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

    # The hosts of the GCD's issue pages
    SITE_HOSTS = %w[comics.org www.comics.org].freeze

    # - user_agent: names the app, such as "MyApp/1.0"
    # - base_url: where the API is, for testing against a server of your own
    # - recorder: is handed each response the GCD answers with, such as comicinfo-local's, to keep
    def initialize user_agent:, base_url: BASE_URL, recorder: nil
      @client = Client.new(base_url:, recorder:, user_agent:)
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

    # The issues with the issue's number in every series from its year whose name contains its series, best first.
    #
    # The GCD writes no cover date in its search results, only a publication date such as "March 2012",
    # so matches are ranked by series name alone.
    def matches issue
      found   = client.find_issues number: issue.number, series: issue.series, year: issue.year
      matches = found.filter_map { match_for it }

      issue.rank matches
    end

    # Everything the GCD knows about the match's issue, as a ComicInfo::Issue
    def issue match
      id = Integer match.id, 10, exception: false
      raise InvalidIssueIDError, match.id unless id

      issue_with_id id
    end

    # Everything the GCD knows about the issue whose GCD page is url, such as
    # https://www.comics.org/issue/911609/, as a ComicInfo::Issue, or nil for any other URL
    def issue_at url
      id = page_issue_id url
      issue_with_id id if id
    end

    private

    attr_reader :client

    # The issue with the GCD's id
    def issue_with_id id
      found = client.issue id

      FoundIssue.new(id:, issue: found).to_issue
    end

    # The GCD's issue ID in an issue page's URL, comics.org/issue/ then the ID, or nil
    def page_issue_id url
      page = URI url.to_s
      return unless SITE_HOSTS.include? page.host

      path_parts = page.path.split('/').reject(&:empty?)
      return unless path_parts.length == 2 && path_parts.first == 'issue'

      Integer path_parts.last, 10, exception: false
    rescue URI::InvalidURIError
      nil
    end

    # One issue from the search, as a match, or nil when its ID can't be read
    def match_for found
      id = issue_id found[:api_url]
      return unless id

      series_name = found[:series_name].to_s
      descriptor  = found[:descriptor].to_s

      Match.new details:  present(found[:publication_date]),
                heading:  "#{series_name} ##{descriptor}",
                id:       id.to_s,
                number:   present(descriptor),
                series:   SeriesName.new(series_name).name,
                site_url: site_url(id)
    end

    # The ID at the end of an issue's API address, such as https://www.comics.org/api/issue/911609/?format=json
    def issue_id api_url
      last_segment = URI(api_url.to_s).path.split('/').last

      Integer last_segment, 10, exception: false
    rescue URI::InvalidURIError
      nil
    end

    # The issue's page on the GCD's site
    def site_url(id) = "https://www.comics.org/issue/#{id}/"

    # The text, trimmed, or nil when it's blank
    def present text
      trimmed = text.to_s.strip

      trimmed unless trimmed.empty?
    end
  end
end
