RSpec.describe ComicInfo::GrandComicsDatabase::Credit do
  it 'is the names, without the notes in parentheses and brackets' do
    signed = described_class.new 'Fiona Staples (credited) (signed as FS); Brian K. Vaughan'

    expect(signed.names).to eq ['Fiona Staples', 'Brian K. Vaughan']
    expect(described_class.new('Alana (featured) (first appearance of Alana); Lying Cat').names).to eq ['Alana', 'Lying Cat']
    expect(described_class.new('Ted Adams [as Teddy] (credited)').names).to eq ['Ted Adams']
  end

  it 'leaves out notes inside notes' do
    expect(described_class.new('Jim Lee (pencils (layouts))').names).to eq ['Jim Lee']
  end

  it 'leaves out names marked uncertain, and None' do
    expect(described_class.new('Jim Lee ?; ?').names).to eq []
    expect(described_class.new('None').names).to eq []
  end

  it 'is nobody when there is no credit' do
    expect(described_class.new('').names).to eq []
    expect(described_class.new(nil).names).to eq []
  end
end
