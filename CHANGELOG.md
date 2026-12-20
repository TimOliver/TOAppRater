# CHANGELOG
All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](http://keepachangelog.com/en/1.0.0/)
and this project adheres to [Semantic Versioning](http://semver.org/spec/v2.0.0.html).

## 3.0.0 - 2026-12-20

### Added
- Swift Package Manager support.
- Unit tests for the Swift package.

### Changed
- Minimum deployment target is now iOS 15.0.
- Removed CocoaPods support.
- The localizations moved to `TOAppRater/Resources`.
- `promptForRating` now uses `requestReviewInScene:` with the foreground active window scene. When no scene is active, it does nothing and doesn't count as an attempt.
- Removed code paths for iOS versions below 15.
- Timestamps are stored in user defaults as doubles. Values saved by earlier versions are still read.

### Fixed
- Crashes when the App Store lookup returned JSON in an unexpected shape, or a null ratings count.
- Saved timestamps being off by up to about a minute, because they were stored as 32-bit floats.
- `setAppID:` keeping a reference to a mutable string instead of copying it.
