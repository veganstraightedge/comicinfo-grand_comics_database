RSpec.describe ComicInfo::GrandComicsDatabase do
  subject(:grand_comics_database) do
    described_class.new base_url:   RSpec.configuration.grand_comics_database_server.base_url,
                        user_agent: GrandComicsDatabaseServer::USER_AGENT
  end

  let(:issue) { ComicInfo.load fixture_path('saga_1_2012.xml') }

  it 'has a version number' do
    expect(ComicInfo::GrandComicsDatabase::VERSION).not_to be_nil
  end

  it 'is credited as the Grand Comics Database' do
    expect(grand_comics_database.name).to eq 'Grand Comics Database'
    expect(grand_comics_database.home_url).to eq 'https://www.comics.org/'
  end

  describe '#missing_details' do
    let(:sentence) { 'The Grand Comics Database needs a Series, a Number and a Year to search for.' }

    it 'is nothing when the issue has a series, a number and a year' do
      expect(grand_comics_database.missing_details(issue)).to be_nil
    end

    it 'asks for a series, a number and a year when any is blank' do
      no_series = ComicInfo.load fixture_path('no_series.xml')
      no_number = ComicInfo.load fixture_path('no_number.xml')
      no_year   = ComicInfo.load fixture_path('no_year.xml')
      blank     = ComicInfo.load fixture_path('blank_number.xml')

      expect(grand_comics_database.missing_details(no_series)).to eq sentence
      expect(grand_comics_database.missing_details(no_number)).to eq sentence
      expect(grand_comics_database.missing_details(no_year)).to eq sentence
      expect(grand_comics_database.missing_details(blank)).to eq sentence
    end
  end

  describe '#matches' do
    it 'is the numbered issue in every series from the year, exact series names first' do
      matches = grand_comics_database.matches issue

      expect(matches.map(&:id)).to eq %w[911609 1015888 946634]
      match = matches.first
      expect(match).to be_a ComicInfo::Match
      expect(match.heading).to eq 'Saga (2012 series) #1 [1st Printing]'
      expect(match.series).to eq 'Saga'
      expect(match.number).to eq '1 [1st Printing]'
      expect(match.cover_date).to be_nil
      expect(match.title).to be_nil
      expect(match.details).to eq 'March 2012'
      expect(match.site_url).to eq 'https://www.comics.org/issue/911609/'
    end

    it 'keeps a series name to one part of the path' do
      slashed = ComicInfo.load fixture_path('spider-man_deadpool_1_2016.xml')

      expect(grand_comics_database.matches(slashed)).to eq []
    end

    it 'raises an HTTP error when the GCD refuses the request' do
      unnamed = described_class.new base_url:   RSpec.configuration.grand_comics_database_server.base_url,
                                    user_agent: ''

      message = 'The Grand Comics Database answered with HTTP status 403.'

      expect { unnamed.matches issue }.to raise_error(ComicInfo::GrandComicsDatabase::HTTPError, message) { expect(it.status).to eq 403 }
    end
  end

  describe '#issue' do
    subject(:found) { grand_comics_database.issue match }

    let(:match) { grand_comics_database.matches(issue).first }

    it 'has everything the GCD knows' do
      expect(found).to be_a ComicInfo::Issue
      expect(found.series).to eq 'Saga'
      expect(found.number).to eq '1'
      expect(found.title).to eq 'Chapter One'
      expect(found.year).to eq 2012
      expect(found.month).to eq 3
      expect(found.day).to eq(-1)
      expect(found.publisher).to eq 'Image Comics Inc.'
      expect(found.genres).to eq ['fantasy', 'science fiction']
      expect(found.summary).to eq ''
      expect(found.web_links).to eq ['https://www.comics.org/issue/911609/']
    end

    it 'gives credits to their roles' do
      expect(found.writer).to eq 'Brian K. Vaughan'
      expect(found.penciller).to eq 'Fiona Staples'
      expect(found.inker).to eq 'Fiona Staples'
      expect(found.colorist).to eq 'Fiona Staples'
      expect(found.letterer).to eq 'Fonografiks, Fiona Staples'
      expect(found.editor).to eq ''
      expect(found.cover_artist).to eq 'Fiona Staples'
      expect(found.characters).to eq %w[Alana Hazel Marko]
    end

    it "raises an error for a match whose ID isn't a number" do
      not_a_number = ComicInfo::Match.new heading: 'Saga #1', id: 'saga-1', series: 'Saga'

      message = 'The Grand Comics Database has no issue with the ID saga-1.'

      expect { grand_comics_database.issue not_a_number }.to raise_error(ComicInfo::GrandComicsDatabase::InvalidIssueIDError, message) { expect(it.id).to eq 'saga-1' }
    end

    it 'raises an HTTP error for an issue the GCD has not got' do
      unknown = ComicInfo::Match.new heading: 'Nothing #1', id: '1', series: 'Nothing'

      expect { grand_comics_database.issue unknown }.to raise_error(ComicInfo::GrandComicsDatabase::HTTPError) { expect(it.status).to eq 404 }
    end
  end

  describe '#issue_at' do
    it 'reads the issue from its GCD page' do
      found = grand_comics_database.issue_at 'https://www.comics.org/issue/911609/'

      expect(found).to be_a ComicInfo::Issue
      expect(found.series).to eq 'Saga'
      expect(found.number).to eq '1'
      expect(found.title).to eq 'Chapter One'
      expect(found.web_links).to eq ['https://www.comics.org/issue/911609/']
    end

    it 'reads an issue page without its slash or www' do
      pages = [
        'https://www.comics.org/issue/911609',
        'https://comics.org/issue/911609/'
      ]

      pages.each do |page|
        expect(grand_comics_database.issue_at(page).number).to eq('1'), page
      end
    end

    it 'is nothing for a URL that is not a GCD issue page' do
      pages = [
        'https://www.comics.org/series/66296/',
        'https://www.comics.org/issue/911609/cover/4/',
        'https://www.comics.org/issue/saga/',
        'https://www.comics.org/',
        'https://example.org/issue/911609/',
        'not a URL'
      ]

      pages.each do |page|
        expect(grand_comics_database.issue_at(page)).to be_nil, page
      end
    end
  end
end
