import SwiftUI

struct PreviewDocument: Identifiable {
    let id = UUID()
    let url: URL
}

struct ContentView: View {
    @State private var activeDocument: PreviewDocument?
    @State private var statusText = "Generate a creative brief, then preview it with Quick Look."

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                GroupBox("What This Demo Does") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("1. Generates a mini product-idea brief as a local file")
                        Text("2. Opens the file with Quick Look preview")
                        Text("3. Lets you share/export from the standard preview UI")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                Button("Generate And Preview Idea Brief") {
                    do {
                        let url = try generateIdeaBrief()
                        activeDocument = PreviewDocument(url: url)
                        statusText = "Preview opened for: \(url.lastPathComponent)"
                    } catch {
                        statusText = "Failed to generate brief: \(error.localizedDescription)"
                    }
                }
                .buttonStyle(.borderedProminent)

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
        }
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
