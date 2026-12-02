#!/bin/sh
set -eu

# Xcode Cloud also calls this hook after tests and failed archives.
[ "${CI_XCODEBUILD_ACTION:-}" = archive ] || exit 0
[ "${CI_XCODEBUILD_EXIT_CODE:-0}" = 0 ] || exit 0

symbols="$CI_ARCHIVE_PATH/dSYMs/Sentinelle.app.dSYM"
config="$CI_ARCHIVE_PATH/Products/Applications/Sentinelle.app/GoogleService-Info.plist"
uploader="$CI_DERIVED_DATA_PATH/SourcePackages/checkouts/firebase-ios-sdk/Crashlytics/upload-symbols"
if [ ! -x "$uploader" ]; then
    uploader="${CI_WORKSPACE_PATH:-$(dirname "$CI_ARCHIVE_PATH")}/SourcePackages/checkouts/firebase-ios-sdk/Crashlytics/upload-symbols"
fi
exec "$uploader" -gsp "$config" -p ios "$symbols"
