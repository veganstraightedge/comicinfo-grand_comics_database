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
end
