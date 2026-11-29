# comicinfo-grand_comics_database

Looks up comic details in the [Grand Comics Database](https://www.comics.org/) (GCD), for the [comicinfo](https://github.com/veganstraightedge/comicinfo) gem.

`ComicInfo::GrandComicsDatabase` is a metadata source: it searches the GCD for an issue, and returns what the GCD knows about the one picked as a `ComicInfo::Issue`. See [Looking Up Details in Online Databases](https://github.com/veganstraightedge/comicinfo/blob/main/doc/metadata-sources.md).

It's the Ruby counterpart of [ComicInfoGrandComicsDatabase.swift](https://github.com/veganstraightedge/ComicInfoGrandComicsDatabase.swift).

## Installation

```ruby
gem 'comicinfo-grand_comics_database'
```

## Usage

```ruby
require 'comicinfo/grand_comics_database'

grand_comics_database = ComicInfo::GrandComicsDatabase.new user_agent: 'MyApp/1.0'

issue   = ComicInfo.load 'path/to/ComicInfo.xml'
matches = grand_comics_database.matches issue    # best first
found   = grand_comics_database.issue matches[0] # after a person picks one
updated = issue.with_blanks_filled_from found
```

- `matches` needs a Series, a Number and a Year; `missing_details` says so when any is blank. The GCD matches series names by substring and lists them alphabetically, so the year, the year the series began, narrows them to the one wanted.
- It finds the issue with the comic's number in every series from that year whose name contains the comic's series, and ranks series named exactly as the comic's first. A match's `series` leaves out the GCD's " (2012 series)" suffix; its `heading` keeps it, and its `details` are the issue's publication date, such as "March 2012".
- `issue` reads the issue: series, number, title (its own, or its first comic story's), year and month, indicia publisher, summary (its comic stories' synopses), credits by role, characters and genres from its comic stories, the cover artist from its cover, and the issue's GCD page as its web link.
- `issue_at` reads the same from an issue's GCD page, such as `https://www.comics.org/issue/911609/`, with no search. It's `nil` for any other URL.
- A request the GCD refuses raises `ComicInfo::GrandComicsDatabase::HTTPError` (with its `status`), and a match ID that isn't a GCD issue ID raises `ComicInfo::GrandComicsDatabase::InvalidIssueIDError` (with its `id`). Both are `ComicInfo::GrandComicsDatabase::Error`s.

## Terms

- The GCD's API needs no key.
- The GCD's data is licensed [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/): whatever shows it must credit and link to the Grand Comics Database (`grand_comics_database.name`, `grand_comics_database.home_url`), and share what's made from it under the same license.
- `user_agent:` names your app to the GCD.

## Development

```sh
bin/setup         # bundle install
bundle exec rake  # specs and RuboCop
```

The specs answer every request from a local server with a recorded GCD response from `spec/fixtures/`, so they need no network.

## License

[MIT](LICENSE.md)
