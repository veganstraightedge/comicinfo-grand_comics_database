module ComicInfo
  class GrandComicsDatabase
    # A key date such as "2012-03-00", as a year and month.
    #
    # The GCD writes 00 for a month or day it doesn't know. The day is left out.
    class KeyDate
      def initialize text
        @parts = text.to_s.split '-'
      end

      # The year, or nil when there isn't one
      def year
        year = Integer @parts[0], 10, exception: false if @parts.length >= 2

        year if year&.between? 1000, 9999
      end

      # The month, 1 to 12, or nil when there isn't one
      def month
        month = Integer @parts[1], 10, exception: false if @parts.length >= 2

        month if month&.between? 1, 12
      end
    end
  end
end
