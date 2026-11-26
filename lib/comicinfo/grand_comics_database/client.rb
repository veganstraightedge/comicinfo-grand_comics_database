require 'json'
require 'net/http'
require 'uri'
require_relative 'errors'

module ComicInfo
  class GrandComicsDatabase
    # Calls the Grand Comics Database API, which needs no key.
    #
    # Results are the GCD's JSON, parsed with symbol keys. See https://www.comics.org/api/
    class Client
      def initialize base_url:, user_agent:
        @base_url   = base_url
        @user_agent = user_agent
      end

      # The issues numbered number, in series whose names contain series, from series that began in year.
      #
      # Only the first page of results is read.
      def find_issues number:, series:, year:
        get('series', 'name', series, 'issue', number, 'year', year)[:results]
      end

      # One issue, stories and all
      def issue(id) = get 'issue', id

      private

      # Calls one API resource, its path in segments, each escaped on its own so a "/" in a series name stays in it
      def get *segments
        path      = segments.map { URI.encode_uri_component it.to_s }.join('/')
        uri       = URI.join @base_url, "#{path}/"
        uri.query = URI.encode_www_form format: 'json'

        response = Net::HTTP.get_response uri, 'User-Agent' => @user_agent
        raise HTTPError, response.code.to_i unless response.is_a? Net::HTTPOK

        JSON.parse response.body, symbolize_names: true
      end
    end
  end
end
