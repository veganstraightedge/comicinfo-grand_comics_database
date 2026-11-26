module ComicInfo
  class GrandComicsDatabase
    # A GCD credit string, such as "Fiona Staples (credited) (signed as FS); Brian K. Vaughan [as BKV]".
    #
    # Characters are written the same way, such as "Alana (featured) (first appearance of Alana); Lying Cat".
    class Credit
      NOTE_ENDS   = [')', ']'].freeze
      NOTE_STARTS = ['(', '['].freeze
      NOBODY      = 'None'.freeze
      SEPARATOR   = ';'.freeze
      UNCERTAIN   = '?'.freeze

      def initialize credit
        @credit = credit.to_s
      end

      # The names, in order. Notes in parentheses and brackets are left out, at any depth,
      # and so are "None" and names marked uncertain with "?".
      def names
        outside_notes.split(SEPARATOR)
                     .map(&:strip)
                     .reject { it.empty? || it == NOBODY || it.end_with?(UNCERTAIN) }
      end

      private

      # The credit with its notes left out
      def outside_notes
        depth = 0

        @credit.each_char.with_object(+'') do |character, outside|
          if NOTE_STARTS.include? character
            depth += 1
          elsif NOTE_ENDS.include? character
            depth = [depth - 1, 0].max
          elsif depth.zero?
            outside << character
          end
        end
      end
    end
  end
end
