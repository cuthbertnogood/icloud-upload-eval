import Foundation
import CloudKit

/// Skeleton — implement so that ICloudUploaderTests pass.
class ICloudUploader: ICloudUploaderProtocol { // adjust name if needed

    func upload(file: URL) throws -> UploadResult {
        // TODO:
        // 1. Check file exists and is readable
        // 2. Sanitize filename for iCloud
        // 3. Detect if package/bundle and handle accordingly (zip or serialize)
        // 4. Perform the actual upload (CKAsset or ubiquity container)
        // 5. Return UploadResult with success + cloud URL

        fatalError("Not implemented — replace with real logic that passes the tests")
    }

    // Suggested helpers
    private func sanitizeFilename(_ name: String) -> String {
        // Replace known bad characters
        var result = name
        let bad = CharacterSet(charactersIn: "&%#?+/:;\"'<>|*\\")
        // ... implement
        return result
    }

    private func isPackage(_ url: URL) -> Bool {
        var isDir: ObjCBool = false
        FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir)
        return isDir.boolValue && url.pathExtension.isEmpty == false
    }
}
