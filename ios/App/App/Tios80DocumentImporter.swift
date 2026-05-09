import Foundation

enum Tios80DocumentImporter {
    static var documentsFolder: URL {
        let documents = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        ).first!
        let folder = documents.appendingPathComponent("Tios80", isDirectory: true)

        try? FileManager.default.createDirectory(
            at: folder,
            withIntermediateDirectories: true
        )

        return folder
    }

    static func importCart(from url: URL) -> Bool {
        guard url.pathExtension.lowercased() == "tic" else {
            return false
        }

        let didStartAccess = url.startAccessingSecurityScopedResource()
        defer {
            if didStartAccess {
                url.stopAccessingSecurityScopedResource()
            }
        }

        let destination = uniqueDestination(for: url.lastPathComponent)

        do {
            if FileManager.default.fileExists(atPath: destination.path) {
                try FileManager.default.removeItem(at: destination)
            }
            try FileManager.default.copyItem(at: url, to: destination)
            NotificationCenter.default.post(
                name: .tios80OpenCart,
                object: nil,
                userInfo: ["path": destination.path]
            )
            return true
        } catch {
            NSLog("Tios80 import failed: %@", String(describing: error))
            return false
        }
    }

    private static func uniqueDestination(for filename: String) -> URL {
        let sanitized = filename.replacingOccurrences(
            of: #"[\\/:*?"<>|]"#,
            with: "_",
            options: .regularExpression
        )
        let base = (sanitized as NSString).deletingPathExtension
        let ext = (sanitized as NSString).pathExtension
        var candidate = documentsFolder.appendingPathComponent(sanitized)
        var suffix = 1

        while FileManager.default.fileExists(atPath: candidate.path) {
            candidate = documentsFolder
                .appendingPathComponent("\(base)-\(suffix).\(ext)")
            suffix += 1
        }

        return candidate
    }
}
