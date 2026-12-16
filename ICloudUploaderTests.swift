import XCTest
@testable import YourApp // Replace with your module name

/// Eval suite for reliable iCloud file upload.
/// These tests must pass without being modified by the coding agent.
final class ICloudUploaderTests: XCTestCase {

    var uploader: ICloudUploader!
    var tempDir: URL!

    override func setUp() {
        super.setUp()
        uploader = ICloudUploader()
        tempDir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try! FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: tempDir)
        super.tearDown()
    }

    // MARK: - Happy path

    func testSimpleTextFileUploads() throws {
        let file = try createTempFile(name: "hello.txt", content: "Hello iCloud")
        let result = try uploader.upload(file: file)
        XCTAssertTrue(result.success)
        XCTAssertNotNil(result.cloudURL)
    }

    // MARK: - Special characters

    func testAmpersandInFilename() throws {
        let file = try createTempFile(name: "Yamaha CP70 & CP80.rcta", content: "data")
        let result = try uploader.upload(file: file)
        XCTAssertTrue(result.success, "& in filename must be handled")
        XCTAssertFalse(result.cloudURL?.lastPathComponent.contains("&") ?? true)
    }

    func testPercentInFilename() throws {
        let file = try createTempFile(name: "file%name.txt", content: "data")
        let result = try uploader.upload(file: file)
        XCTAssertTrue(result.success)
        XCTAssertFalse(result.cloudURL?.lastPathComponent.contains("%") ?? true)
    }

    func testAccentedCharacters() throws {
        let file = try createTempFile(name: "café-menu.pdf", content: "data")
        let result = try uploader.upload(file: file)
        XCTAssertTrue(result.success)
    }

    func testSemicolonInFilename() throws {
        let file = try createTempFile(name: "report;final.pdf", content: "data")
        let result = try uploader.upload(file: file)
        XCTAssertTrue(result.success)
    }

    func testMultipleSpecialCharacters() throws {
        let file = try createTempFile(name: "appium !@#$%^&_-+={}l[] ;\'.,_ ; logs.pdf", content: "data")
        let result = try uploader.upload(file: file)
        XCTAssertTrue(result.success)
    }

    // MARK: - Package files

    func testPagesPackage() throws {
        // Simulate a package by creating a directory with Contents
        let package = tempDir.appendingPathComponent("Document.pages")
        try FileManager.default.createDirectory(at: package, withIntermediateDirectories: true)
        try "content".write(to: package.appendingPathComponent("Index.zip"), atomically: true, encoding: .utf8)
        let result = try uploader.upload(file: package)
        XCTAssertTrue(result.success, "Package files must be uploaded (zipped or serialized)")
    }

    // MARK: - Edge sizes

    func testEmptyFile() throws {
        let file = try createTempFile(name: "empty.txt", content: "")
        let result = try uploader.upload(file: file)
        XCTAssertTrue(result.success)
    }

    func testLargeFile() throws {
        // 10 MB synthetic file
        let data = Data(repeating: 0xAB, count: 10 * 1024 * 1024)
        let file = tempDir.appendingPathComponent("large.bin")
        try data.write(to: file)
        let result = try uploader.upload(file: file)
        XCTAssertTrue(result.success)
    }

    // MARK: - Error handling

    func testNonExistentFile() {
        let missing = tempDir.appendingPathComponent("does-not-exist.txt")
        XCTAssertThrowsError(try uploader.upload(file: missing))
    }

    // MARK: - Helpers

    private func createTempFile(name: String, content: String) throws -> URL {
        let url = tempDir.appendingPathComponent(name)
        try content.write(to: url, atomically: true, encoding: .utf8)
        return url
    }
}

// Expected public API that the implementation must provide
protocol ICloudUploader {
    func upload(file: URL) throws -> UploadResult
}

struct UploadResult {
    let success: Bool
    let cloudURL: URL?
    let error: Error?
}
