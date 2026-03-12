import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = QuickLookLabViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    heroCard
                    actionRow
                    statusCard
                    recentItemsCard
                }
                .padding(16)
            }
            .background(backgroundGradient.ignoresSafeArea())
            .navigationTitle("Quick Look Studio")
            .sheet(item: $viewModel.activePreview) { preview in
                QuickLookPreviewSheet(asset: preview) {
                    viewModel.closePreview()
                }
            }
            .fileImporter(
                isPresented: $viewModel.isFileImporterPresented,
                allowedContentTypes: [viewModel.usdzType],
                allowsMultipleSelection: false
            ) { result in
                viewModel.handleFileImport(result)
            }
        }
    }

    private var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color(uiColor: .systemGroupedBackground),
                Color(uiColor: .secondarySystemGroupedBackground)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("3D Preview Workflow")
                .font(.headline)
            Text("Use Quick Look to review USDZ models from Files with native preview and sharing. You can also generate a text brief preview for documentation workflows.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardBackground(cornerRadius: 14))
    }

    private var actionRow: some View {
        HStack(spacing: 10) {
            Button {
                viewModel.handleImportUSDZTapped()
            } label: {
                Label("Import USDZ", systemImage: "cube.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)

            Button {
                viewModel.handleGenerateBriefTapped()
            } label: {
                Label("Preview Brief", systemImage: "doc.text.magnifyingglass")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
        }
    }

    private var statusCard: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "info.circle.fill")
                .foregroundStyle(.blue)
            Text(viewModel.statusText)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .background(cardBackground(cornerRadius: 12))
    }

    private var recentItemsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Recent Previews")
                .font(.headline)

            if viewModel.recentAssets.isEmpty {
                Text("No previews yet. Import a USDZ model to get started.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(viewModel.recentAssets) { asset in
                    HStack(spacing: 10) {
                        Image(systemName: asset.source == .importedUSDZ ? "cube.transparent.fill" : "doc.text")
                            .foregroundStyle(asset.source == .importedUSDZ ? .teal : .indigo)
                            .frame(width: 22)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(asset.url.lastPathComponent)
                                .font(.subheadline.weight(.medium))
                                .lineLimit(1)
                            Text("\(asset.source.rawValue) • \(asset.fileSize)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer(minLength: 8)

                        Button("Open") {
                            viewModel.reopen(asset)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }
                    .padding(.vertical, 2)
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardBackground(cornerRadius: 14))
    }

    private func cardBackground(cornerRadius: CGFloat) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        return shape
            .fill(Color(uiColor: .secondarySystemBackground))
            .overlay(shape.stroke(Color.primary.opacity(0.08), lineWidth: 1))
    }
}
