RSpec.describe ComicInfo::GrandComicsDatabase::SeriesName do
  it "is the name without the GCD's year suffix" do
    expect(described_class.new('Saga (2012 series)').name).to eq 'Saga'
    uncertain_year = described_class.new 'Demi: Erotic Saga of a Demoness (1996 ? series)'

    expect(uncertain_year.name).to eq 'Demi: Erotic Saga of a Demoness'
  end

  it 'is the name as it is without the suffix' do
    expect(described_class.new('No Year Suffix').name).to eq 'No Year Suffix'
    expect(described_class.new(nil).name).to eq ''
  end
end
