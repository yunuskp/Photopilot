import Foundation
import Photos

struct SimilarGroupsCache {
    struct GroupPayload: Codable {
        let title: String
        let subtitle: String
        let localIdentifiers: [String]
        let recommendation: SimilarGroupRecommendationDecision?
    }

    struct Entry: Codable {
        let signature: String
        let batchStartIndex: Int
        let analyzedAssetCount: Int
        let createdAt: Date
        let scanMode: SimilarScanMode
        let groups: [GroupPayload]
        let analyzerBucketCount: Int
        let analyzerLargestBucketSize: Int
        let analyzerAnalyzedCount: Int
        let analyzerFallbackUsed: Bool
        let diagnostics: SimilarAnalysisDiagnostics
    }

    static func diagnostics(
        from entry: Entry,
        requestedCandidateCount: Int
    ) -> SimilarAnalysisDiagnostics {
        entry.diagnostics
    }

    private let storageURL: URL
    private let fileManager: FileManager
    private let jsonEncoder: JSONEncoder
    private let jsonDecoder: JSONDecoder

    init(
        storageURL: URL = SimilarGroupsCache.defaultStorageURL(),
        fileManager: FileManager = .default
    ) {
        self.storageURL = storageURL
        self.fileManager = fileManager
        self.jsonEncoder = JSONEncoder()
        self.jsonEncoder.dateEncodingStrategy = .iso8601
        self.jsonDecoder = JSONDecoder()
        self.jsonDecoder.dateDecodingStrategy = .iso8601
    }

    func loadEntry(signature: String, batchStartIndex: Int, scanMode: SimilarScanMode) -> Entry? {
        guard let entries = loadEntries() else { return nil }
        return entries.first {
            $0.signature == signature && $0.batchStartIndex == batchStartIndex && $0.scanMode == scanMode
        }
    }

    func saveEntry(_ entry: Entry) {
        var entries = loadEntries() ?? []
        entries.removeAll {
            $0.signature == entry.signature && $0.batchStartIndex == entry.batchStartIndex && $0.scanMode == entry.scanMode
        }
        entries.insert(entry, at: 0)
        writeEntries(Array(entries.prefix(16)))
    }

    func clear() {
        guard fileManager.fileExists(atPath: storageURL.path) else { return }
        try? fileManager.removeItem(at: storageURL)
    }

    static func signature(for assets: [PHAsset]) -> String {
        let prefix = assets.prefix(40).map { "\($0.localIdentifier)-\($0.pixelWidth)x\($0.pixelHeight)-\($0.creationDate?.timeIntervalSince1970 ?? 0)" }
        return prefix.joined(separator: "|") + "#\(assets.count)"
    }

    private func loadEntries() -> [Entry]? {
        guard let data = try? Data(contentsOf: storageURL) else { return nil }
        return try? jsonDecoder.decode([Entry].self, from: data)
    }

    private func writeEntries(_ entries: [Entry]) {
        ensureParentDirectoryExists()
        guard let data = try? jsonEncoder.encode(entries) else { return }
        try? data.write(to: storageURL, options: .atomic)
    }

    private func ensureParentDirectoryExists() {
        let directory = storageURL.deletingLastPathComponent()
        guard !fileManager.fileExists(atPath: directory.path) else { return }
        try? fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    private static func defaultStorageURL() -> URL {
        let baseURL = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
        return baseURL
            .appendingPathComponent("PhotoPilot", isDirectory: true)
            .appendingPathComponent("SimilarGroupsCache.json")
    }
}
