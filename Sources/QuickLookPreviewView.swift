import QuickLook
import SwiftUI

struct QuickLookPreviewSheet: View {
    let asset: PreviewAsset
    let onClose: () -> Void

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                metadataBar
                Divider()
                QuickLookPreviewView(fileURL: asset.url)
            }
            .navigationTitle(asset.source == .importedUSDZ ? "USDZ Preview" : "Document Preview")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") { onClose() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    ShareLink(item: asset.url) {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
            }
        }
    }

    private var metadataBar: some View {
        HStack(spacing: 12) {
            Image(systemName: asset.source == .importedUSDZ ? "cube.fill" : "doc.text.fill")
                .foregroundStyle(asset.source == .importedUSDZ ? .teal : .indigo)
                .imageScale(.large)

            VStack(alignment: .leading, spacing: 2) {
                Text(asset.url.lastPathComponent)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                Text("\(asset.source.rawValue) • \(asset.fileSize)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(12)
        .background(Color(.secondarySystemBackground))
    }
}

struct QuickLookPreviewView: UIViewControllerRepresentable {
    let fileURL: URL

    func makeCoordinator() -> Coordinator {
        Coordinator(fileURL: fileURL)
    }

    func makeUIViewController(context: Context) -> QLPreviewController {
        let controller = QLPreviewController()
        controller.dataSource = context.coordinator
        return controller
    }

    func updateUIViewController(_ uiViewController: QLPreviewController, context: Context) {
        context.coordinator.fileURL = fileURL
        uiViewController.reloadData()
    }

    final class Coordinator: NSObject, QLPreviewControllerDataSource {
        var fileURL: URL

        init(fileURL: URL) {
            self.fileURL = fileURL
        }

        func numberOfPreviewItems(in controller: QLPreviewController) -> Int {
            1
        }

        func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem {
            fileURL as NSURL
        }
    }
}
