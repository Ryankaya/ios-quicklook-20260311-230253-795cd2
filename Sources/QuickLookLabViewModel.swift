import Foundation
import UniformTypeIdentifiers

enum PreviewSource: String, Codable {
    case generatedBrief = "Generated Brief"
    case importedUSDZ = "Imported USDZ"
}

struct PreviewAsset: Identifiable, Codable, Equatable {
    let id: UUID
    let url: URL
    let source: PreviewSource
    let createdAt: Date
    let fileSize: String

    init(
        id: UUID = UUID(),
        url: URL,
        source: PreviewSource,
        createdAt: Date = Date(),
        fileSize: String
    ) {
        self.id = id
        self.url = url
        self.source = source
        self.createdAt = createdAt
        self.fileSize = fileSize
    }
}

enum QuickLookLabError: LocalizedError {
    case noFileSelected
    case wrongFileType
    case invalidUSDZPackage

    var errorDescription: String? {
        switch self {
        case .noFileSelected:
            return "No file selected."
        case .wrongFileType:
            return "Please select a .usdz file."
        case .invalidUSDZPackage:
            return "This file is not a valid USDZ package."
        }
    }
}

protocol QuickLookFileServicing {
    var usdzType: UTType { get }
    func generateIdeaBrief() throws -> PreviewAsset
    func prepareUSDZForPreview(from pickedURL: URL) throws -> PreviewAsset
}

struct QuickLookFileService: QuickLookFileServicing {
    let usdzType = UTType(filenameExtension: "usdz") ?? .data

    func generateIdeaBrief() throws -> PreviewAsset {
        let fileName = "IdeaBrief-\(Int(Date().timeIntervalSince1970)).txt"
        let destination = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)

        let lines = [
            "IDEA BRIEF",
            "-----------",
            "Concept: Pocket Neighborhood Time-Bank",
            "Problem: People need help with small tasks but lack trusted micro-coordination.",
            "Solution: Exchange 15-minute help sessions (dog walk, tech help, grocery pickup) with local trust scoring.",
            "MVP: Offer/Request cards + in-app timer + simple completion confirmations.",
            "Success Metric: Weekly completed exchanges per active neighborhood cluster."
        ]

        try lines.joined(separator: "\n").write(to: destination, atomically: true, encoding: .utf8)

        return PreviewAsset(
            url: destination,
            source: .generatedBrief,
            fileSize: readableSize(for: destination)
        )
    }

    func prepareUSDZForPreview(from pickedURL: URL) throws -> PreviewAsset {
        let hasScopedAccess = pickedURL.startAccessingSecurityScopedResource()
        defer {
            if hasScopedAccess {
                pickedURL.stopAccessingSecurityScopedResource()
            }
        }

        guard pickedURL.pathExtension.lowercased() == "usdz" else {
            throw QuickLookLabError.wrongFileType
        }

        let destination = FileManager.default.temporaryDirectory
            .appendingPathComponent("ModelPreview-\(UUID().uuidString).usdz")

        if FileManager.default.fileExists(atPath: destination.path) {
            try FileManager.default.removeItem(at: destination)
        }

        try FileManager.default.copyItem(at: pickedURL, to: destination)

        guard isLikelyUSDZArchive(fileURL: destination) else {
            throw QuickLookLabError.invalidUSDZPackage
        }

        return PreviewAsset(
            url: destination,
            source: .importedUSDZ,
            fileSize: readableSize(for: destination)
        )
    }

    private func readableSize(for fileURL: URL) -> String {
        guard
            let values = try? fileURL.resourceValues(forKeys: [.fileSizeKey]),
            let bytes = values.fileSize
        else {
            return "Unknown"
        }

        return ByteCountFormatter.string(fromByteCount: Int64(bytes), countStyle: .file)
    }

    private func isLikelyUSDZArchive(fileURL: URL) -> Bool {
        guard let handle = try? FileHandle(forReadingFrom: fileURL) else {
            return false
        }
        defer { try? handle.close() }

        do {
            let header = try handle.read(upToCount: 4)
            guard let header, header.count == 4 else {
                return false
            }

            // USDZ is a ZIP package; local header bytes should be PK\x03\x04.
            return header[0] == 0x50 &&
                header[1] == 0x4B &&
                header[2] == 0x03 &&
                header[3] == 0x04
        } catch {
            return false
        }
    }
}

@MainActor
final class QuickLookLabViewModel: ObservableObject {
    @Published var activePreview: PreviewAsset?
    @Published var statusText = "Import a USDZ model or generate a brief to preview with Quick Look."
    @Published var isFileImporterPresented = false
    @Published var recentAssets: [PreviewAsset] = []

    let usdzType: UTType

    private let fileService: QuickLookFileServicing

    init(fileService: QuickLookFileServicing = QuickLookFileService()) {
        self.fileService = fileService
        self.usdzType = fileService.usdzType
    }

    func handleGenerateBriefTapped() {
        do {
            let brief = try fileService.generateIdeaBrief()
            present(brief)
            statusText = "Brief generated and preview opened."
        } catch {
            statusText = "Failed to generate brief: \(error.localizedDescription)"
        }
    }

    func handleImportUSDZTapped() {
        isFileImporterPresented = true
    }

    func handleFileImport(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let selectedURL = urls.first else {
                statusText = QuickLookLabError.noFileSelected.localizedDescription
                return
            }

            do {
                let model = try fileService.prepareUSDZForPreview(from: selectedURL)
                present(model)
#if targetEnvironment(simulator)
                statusText = "USDZ loaded. Simulator may show text-only output. For full 3D/AR preview, use a physical iPhone/iPad."
#else
                statusText = "USDZ model imported and preview opened."
#endif
            } catch {
                statusText = "Import failed: \(error.localizedDescription)"
            }
        case .failure(let error):
            statusText = "File import failed: \(error.localizedDescription)"
        }
    }

    func closePreview() {
        activePreview = nil
    }

    func reopen(_ asset: PreviewAsset) {
        activePreview = asset
        statusText = "Reopened: \(asset.url.lastPathComponent)"
    }

    private func present(_ asset: PreviewAsset) {
        activePreview = asset

        recentAssets.removeAll { $0.url == asset.url }
        recentAssets.insert(asset, at: 0)
        if recentAssets.count > 6 {
            recentAssets.removeLast(recentAssets.count - 6)
        }
    }
}
