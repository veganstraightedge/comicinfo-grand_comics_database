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
      # - recorder: answers record(url:, body:), and is handed each response, parsed, or nil
      def initialize base_url:, user_agent:, recorder: nil
        @base_url   = base_url
        @recorder   = recorder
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

        body = JSON.parse response.body, symbolize_names: true
        @recorder&.record(url: uri.to_s, body:)

        body
      end
    end
  end
end
