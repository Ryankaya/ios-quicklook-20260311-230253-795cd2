import SwiftUI
import UniformTypeIdentifiers

struct PreviewDocument: Identifiable {
    let id = UUID()
    let url: URL
}

struct ContentView: View {
    @State private var activeDocument: PreviewDocument?
    @State private var statusText = "Generate a brief or pick a USDZ model, then preview with Quick Look."
    @State private var isFileImporterPresented = false
    private let usdzType = UTType(filenameExtension: "usdz") ?? .data

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                GroupBox("What This Demo Does") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("1. Generates a mini product-idea brief as a local file")
                        Text("2. Lets you pick a .usdz model file from Files")
                        Text("3. Opens the selected file in Quick Look")
                        Text("4. Supports share/export from the standard preview UI")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                HStack(spacing: 10) {
                    Button("Generate Brief Preview") {
                        do {
                            let url = try generateIdeaBrief()
                            activeDocument = PreviewDocument(url: url)
                            statusText = "Preview opened for: \(url.lastPathComponent)"
                        } catch {
                            statusText = "Failed to generate brief: \(error.localizedDescription)"
                        }
                    }
                    .buttonStyle(.borderedProminent)

                    Button("Pick USDZ From Files") {
                        isFileImporterPresented = true
                    }
                    .buttonStyle(.bordered)
                }

                Text(statusText)
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                Spacer()
            }
            .padding()
            .navigationTitle("Quick Look Lab")
            .sheet(item: $activeDocument) { doc in
                QuickLookPreviewView(fileURL: doc.url)
            }
            .fileImporter(
                isPresented: $isFileImporterPresented,
                allowedContentTypes: [usdzType],
                allowsMultipleSelection: false
            ) { result in
                handleFileImport(result)
            }
        }
    }

    private func handleFileImport(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let selectedURL = urls.first else {
                statusText = "No file selected."
                return
            }

            do {
                let previewURL = try prepareUSDZForPreview(from: selectedURL)
                activeDocument = PreviewDocument(url: previewURL)
                statusText = "USDZ preview opened for: \(previewURL.lastPathComponent)"
            } catch {
                statusText = "Failed to import model: \(error.localizedDescription)"
            }
        case .failure(let error):
            statusText = "File import failed: \(error.localizedDescription)"
        }
    }

    private func prepareUSDZForPreview(from pickedURL: URL) throws -> URL {
        let hasScopedAccess = pickedURL.startAccessingSecurityScopedResource()
        defer {
            if hasScopedAccess {
                pickedURL.stopAccessingSecurityScopedResource()
            }
        }

        guard pickedURL.pathExtension.lowercased() == "usdz" else {
            throw NSError(
                domain: "QuickLookLab",
                code: 1001,
                userInfo: [NSLocalizedDescriptionKey: "Please select a .usdz file."]
            )
        }

        let destination = FileManager.default.temporaryDirectory
            .appendingPathComponent("ModelPreview-\(UUID().uuidString).usdz")

        if FileManager.default.fileExists(atPath: destination.path) {
            try FileManager.default.removeItem(at: destination)
        }

        try FileManager.default.copyItem(at: pickedURL, to: destination)

        guard isLikelyUSDZArchive(fileURL: destination) else {
            throw NSError(
                domain: "QuickLookLab",
                code: 1002,
                userInfo: [NSLocalizedDescriptionKey: "This file does not look like a valid USDZ package."]
            )
        }

#if targetEnvironment(simulator)
        statusText = "USDZ selected. On Simulator, Quick Look may show text. Use a real iPhone/iPad for 3D/AR rendering."
#endif
        return destination
    }

    private func isLikelyUSDZArchive(fileURL: URL) -> Bool {
        guard let handle = try? FileHandle(forReadingFrom: fileURL) else {
            return false
        }
        defer {
            try? handle.close()
        }

        let data = try? handle.read(upToCount: 4)
        guard let data, data.count == 4 else {
            return false
        }

        // USDZ is a ZIP package; local-file header starts with "PK\003\004".
        return data[0] == 0x50 && data[1] == 0x4B
    }

    private func generateIdeaBrief() throws -> URL {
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
        return destination
    }
}
