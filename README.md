# QuickLookIdeaPreview

A practical SwiftUI iOS app that demonstrates Quick Look in two flows:
- generate a local idea brief and preview it immediately,
- import a `.usdz` 3D model from Files and preview it in-app.

## Feature Demonstrated
- `QLPreviewController` presentation from SwiftUI (`UIViewControllerRepresentable`)
- `QLPreviewControllerDataSource` for local-file preview items
- `fileImporter`-driven USDZ model selection
- share/export from preview sheet
- Practical flows:
  - generate report/brief -> preview/share
  - 3D product model (`.usdz`) import -> preview/share

## Architecture
Implemented with MVVM:
- `ContentView.swift`: view composition and UI state bindings
- `QuickLookLabViewModel.swift`: view model, model types, and file service abstraction
- `QuickLookPreviewView.swift`: Quick Look wrapper + preview sheet UI

## UX Improvements
- Cleaner card-based dashboard
- Recent previews list with one-tap reopen
- Preview sheet metadata header
- Explicit **Close** button in preview sheet toolbar
- Better USDZ validation and simulator guidance message

## Apple Documentation Used
- https://developer.apple.com/documentation/quicklook
- https://developer.apple.com/documentation/quicklook/qlpreviewcontroller
- https://developer.apple.com/documentation/quicklook/qlpreviewcontrollerdatasource

## Run
1. Open `QuickLookIdeaPreview.xcodeproj` in Xcode.
2. Run the app.
3. Tap **Generate Brief Preview** for text flow, or **Pick USDZ From Files** for 3D flow.
