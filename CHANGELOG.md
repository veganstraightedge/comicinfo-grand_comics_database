# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.3.0] - 2026-12-01

### Added
- `ComicInfo::GrandComicsDatabase.new(recorder:)`: an object answering `record(url:, body:)`, handed each response the GCD answers with, parsed, such as [comicinfo-local](https://github.com/veganstraightedge/comicinfo-local)'s recorder, to keep. Refused requests aren't handed to it

## [0.2.0] - 2026-11-28

### Added
- `ComicInfo::GrandComicsDatabase#issue_at(url)`: the issue whose GCD page is a URL, such as one a person pasted, read with no search. It's `nil` for any other URL

## [0.1.0] - 2026-11-28

### Added
- `ComicInfo::GrandComicsDatabase`, a metadata source for the [Grand Comics Database](https://www.comics.org/). `matches(issue)` needs a series, number and year, and finds the issue with the comic's number in every series from that year whose name contains the comic's series, exact series names first. `issue(match)` reads the picked issue into a `ComicInfo::Issue`: series, number, title, year and month, indicia publisher, summary, credits by role, characters, genres, cover artist, and its GCD page
- `ComicInfo::GrandComicsDatabase::HTTPError` and `ComicInfo::GrandComicsDatabase::InvalidIssueIDError`: an HTTP error status, or a match ID that isn't a GCD issue ID
