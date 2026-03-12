# QuickLookIdeaPreview

A minimal SwiftUI iOS app that demonstrates Quick Look in two practical flows:
- generate a local idea brief and preview it immediately,
- import a `.usdz` 3D model from Files and preview it in-app.

## Feature Demonstrated
- `QLPreviewController` presentation from SwiftUI (`UIViewControllerRepresentable`)
- `QLPreviewControllerDataSource` for local-file preview items
- Practical flows:
  - generate report/brief -> preview/share
  - 3D product model (`.usdz`) import -> preview/share

## Apple Documentation Used
- https://developer.apple.com/documentation/quicklook
- https://developer.apple.com/documentation/quicklook/qlpreviewcontroller
- https://developer.apple.com/documentation/quicklook/qlpreviewcontrollerdatasource

## Run
1. Open `QuickLookIdeaPreview.xcodeproj` in Xcode.
2. Run the app.
3. Tap **Generate Brief Preview** for text flow, or **Pick USDZ From Files** for 3D flow.
