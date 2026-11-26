module ComicInfo
  class GrandComicsDatabase
    # A series name as the GCD writes it, such as "Saga (2012 series)"
    class SeriesName
      SUFFIX_END   = ' series)'.freeze
      SUFFIX_START = ' ('.freeze

      def initialize name
        @name = name.to_s
      end

      # The name without the GCD's " (2012 series)" suffix
      def name
        return @name unless @name.end_with? SUFFIX_END

        suffix_start = @name.rindex SUFFIX_START
        return @name unless suffix_start

        @name[...suffix_start]
      end
    end
  end
end
