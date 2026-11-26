module ComicInfo
  class GrandComicsDatabase
    # Why a Grand Comics Database request failed
    class Error < ComicInfo::Error; end

    # The GCD answered with an HTTP error status, such as 404 or 503
    class HTTPError < Error
      attr_reader :status

      def initialize status
        @status = status
        super("The Grand Comics Database answered with HTTP status #{status}.")
      end
    end

    # A match's ID isn't a GCD issue ID, which is a number
    class InvalidIssueIDError < Error
      attr_reader :id

      def initialize id
        @id = id
        super("The Grand Comics Database has no issue with the ID #{id}.")
      end
    end
  end
end
