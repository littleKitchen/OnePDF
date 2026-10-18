# OnePDF 1.0 Release Checklist

## Done in this workspace

- App icon asset catalog populated.
- App icon PNG files are RGB with no alpha channel.
- App display name set to OnePDF.
- Minimum deployment target changed from iOS 26.2 to iOS 17.0.
- Camera usage description is present.
- Privacy manifest added with no tracking, no collected data, and no required-reason API declarations.
- App Store metadata drafted.
- Privacy policy drafted in Markdown and HTML.
- Support page drafted.
- App Review notes drafted.
- 6.9-inch iPhone screenshots generated in `Release/Screenshots`.
- App Store Connect export options added in `Release/ExportOptions-AppStoreConnect.plist`.

## Do in App Store Connect

1. Create or select the OnePDF app record.
2. Confirm the Bundle ID matches the Xcode project: `Yuxuan.OnePDF`.
3. Upload an archive built with Xcode 26 or later.
4. Use this public Privacy Policy URL in App Store Connect: `https://littlekitchen.github.io/onepdf-support/privacy/`.
5. Use this public Support URL in App Store Connect: `https://littlekitchen.github.io/onepdf-support/support/`.
6. Paste metadata from `Release/AppStoreMetadata.md`.
7. Upload screenshots from `Release/Screenshots`.
8. Answer App Privacy as Data Not Collected.
9. Answer age rating questions: no user-generated content, no unrestricted web access, no gambling, no purchases, no ads, no mature content.
10. Submit for review.

## Final Local Verification Command

Run this from the repo root after signing is available:

```sh
xcodebuild -project OnePDF/OnePDF.xcodeproj -scheme OnePDF -configuration Release -destination 'generic/platform=iOS' archive
```

This workspace has already archived successfully at:

```sh
/private/tmp/easypdf-release/OnePDF.xcarchive
```

It has also exported successfully at:

```sh
/private/tmp/easypdf-release/export/OnePDF.ipa
```

A local copy is saved in the workspace at:

```sh
Release/Build/OnePDF.ipa
```

`Release/Build/` is intentionally ignored by git because the IPA is a build artifact.
