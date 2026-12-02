RSpec.describe ComicInfo::GrandComicsDatabase do
  subject(:grand_comics_database) do
    described_class.new base_url:   base_url,
                        recorder:   recorded,
                        user_agent: GrandComicsDatabaseServer::USER_AGENT
  end

  let(:base_url) { RSpec.configuration.grand_comics_database_server.base_url }
  let(:issue)    { ComicInfo.load fixture_path('saga_1_2012.xml') }
  let(:recorded) { RecordedResponses.new }

  it 'hands the recorder each response, parsed, with its URL' do
    match = grand_comics_database.matches(issue).first
    grand_comics_database.issue match

    expect(recorded.urls).to eq ["#{base_url}series/name/Saga/issue/1/year/2012/?format=json",
                                 "#{base_url}issue/911609/?format=json"]
    expect(recorded.all.last.body[:series_name]).to eq 'Saga (2012 series)'
  end

  it 'hands it nothing when the GCD refuses' do
    refused = described_class.new base_url:, recorder: recorded, user_agent: 'Refused/1.0'

    expect { refused.matches issue }.to raise_error ComicInfo::GrandComicsDatabase::HTTPError
    expect(recorded.all).to be_empty
  end
end
