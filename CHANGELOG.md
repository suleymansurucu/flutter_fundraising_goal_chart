# Flutter Fundraising Goal Chart Changelog

* All notable changes to this project will be documented in this file.
* The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project  adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
* This template is based on [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/).

### Guiding Principles

- Changelogs are for humans, not machines.
- There should be an entry for every single version.
- The same types of changes should be grouped.
- Versions and sections should be linkable.
- The latest version comes first.
- The release date of each version is displayed.
- Mention whether you follow [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

### Types of changes

- `Added` for new features.
- `Changed` for changes in existing functionality.
- `Deprecated` for soon-to-be removed features.
- `Removed` for now removed features.
- `Fixed` for any bug fixes.
- `Security` in case of vulnerabilities.
- `Performance` for improvements in performance.
- `Style` for changes that do not affect the meaning of the code (white-space, formatting, missing semi-colons, etc)
- `Docs` for documentation only changes
- `Build` for changes that affect the build system or external dependencies (example scopes: gulp, broccoli, npm)

### [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/)

A specification for adding human and machine readable meaning to commit messages.

- `feat` a new feature
- `fix` a bug fix
- `docs` documentation only changes
- `style` changes that do not affect the meaning of the code (white-space, formatting, missing semi-colons, etc)
- `refactor` a code change that neither fixes a bug nor adds a feature
- `perf` a code change that improves performance
- `test` adding missing tests or correcting existing tests
- `build` changes that affect the build system or external dependencies (example scopes: gulp, broccoli, npm)
- `chore` other changes
- **BREAKING CHANGE**: a commit that has a footer BREAKING CHANGE:, or appends a ! after the type/scope, introduces a breaking API change (correlating with MAJOR in Semantic Versioning). A BREAKING  CHANGE can be part of commits of any type.

---

### Well-known flutter-analyzer issues


---

### Appendix Issues

# Releases
## 0.0.1 - First Release - 2025-03-17



---

@formatter:off

# Releases

## [2.0.0] - 2026-12-27

### Security
- Firestore rules now restrict profiles, campaigns and donations to their owner. Before, profiles were readable by anyone and any signed-in user could change other users' data.
- Shared charts read a separate document in which hidden donor names are masked.
- Added a Content Security Policy and other security headers.

### Added
- Share link for viewers without an account, off by default.
- Thermometer chart, full-screen presentation, more currencies, CSV export, donor search.
- Account deletion, and privacy and terms pages.
- Public pages as plain HTML, with a guide, FAQ, sitemap, structured data and llms.txt.
- Tests for the app and for the security rules.

### Changed
- Donations are entered, corrected and shared on one campaign page.
- Addresses no longer contain `#`. Old links are redirected.

### Fixed
- Reloading a page no longer loses the session or crashes.
- Saving a profile, exporting donations and changing a password now work and report errors.
- Amounts use the campaign's currency instead of always `$`.
- Renaming a community keeps its donations; deleting a campaign deletes them.
- Browsers no longer keep outdated app files for up to a year.

### Removed
- Placeholder testimonials and usage figures.

## [Unreleased]()
### Added
- Added new variable in the fundraising ViewModel for better logic handling (isLoading).

### Changed
- Improved UI and performance in the donation entry page.

### Fixed
- None

### Removed
- Removed redundant code in the donation list page to enhance maintainability.

### BREAKING CHANGES
- None


---
