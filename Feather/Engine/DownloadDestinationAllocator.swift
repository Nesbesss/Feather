import Foundation

/// Chooses unique download names while accounting for destinations that have been
/// handed to WebKit but do not exist on disk yet.
struct DownloadDestinationAllocator {
    private var reserved: Set<URL> = []
    private let fileExists: (URL) -> Bool

    init(fileExists: @escaping (URL) -> Bool = { FileManager.default.fileExists(atPath: $0.path) }) {
        self.fileExists = fileExists
    }

    mutating func destination(in folder: URL, for filename: String) -> URL {
        let name = filename.isEmpty ? "Download" : filename
        var candidate = folder.appendingPathComponent(name)
        let base = (name as NSString).deletingPathExtension
        let ext = (name as NSString).pathExtension
        var counter = 2
        while fileExists(candidate) || reserved.contains(candidate) {
            candidate = folder.appendingPathComponent(ext.isEmpty ? "\(base) \(counter)" : "\(base) \(counter).\(ext)")
            counter += 1
        }
        reserved.insert(candidate)
        return candidate
    }

    mutating func release(_ url: URL) {
        reserved.remove(url)
    }
}
