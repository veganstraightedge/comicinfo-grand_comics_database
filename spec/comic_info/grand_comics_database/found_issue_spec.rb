RSpec.describe ComicInfo::GrandComicsDatabase::FoundIssue do
  it "is summed up by its comic stories' synopses" do
    issue = {
      story_set: [
        { synopsis: 'A cover.', type: 'cover' },
        { synopsis: 'Two deserters produce a child.', type: 'comic story' },
        { synopsis: 'They run.', type: 'comic story' }
      ]
    }

    found = described_class.new(id: 1, issue:).to_issue

    expect(found.summary).to eq 'Two deserters produce a child. They run.'
  end

  it "is titled with its own title before its first story's" do
    issue = { story_set: [{ title: 'Chapter One', type: 'comic story' }], title: "The Issue's Own" }

    found = described_class.new(id: 1, issue:).to_issue

    expect(found.title).to eq "The Issue's Own"
  end

  it 'leaves out a month the GCD does not know' do
    found = described_class.new(id: 1, issue: { key_date: '2012-00-00' }).to_issue

    expect(found.year).to eq 2012
    expect(found.month).to eq(-1)
  end
end
