import XCTest

final class DownloadDestinationAllocatorTests: XCTestCase {
    func testPendingDestinationsAreReservedUntilReleased() {
        var allocator = DownloadDestinationAllocator { _ in false }
        let folder = URL(fileURLWithPath: "/tmp/FeatherDownloads")

        let first = allocator.destination(in: folder, for: "report.pdf")
        let second = allocator.destination(in: folder, for: "report.pdf")

        XCTAssertEqual(first.lastPathComponent, "report.pdf")
        XCTAssertEqual(second.lastPathComponent, "report 2.pdf")

        allocator.release(first)
        XCTAssertEqual(allocator.destination(in: folder, for: "report.pdf"), first)
    }

    func testExistingFilesAreStillSkipped() {
        let folder = URL(fileURLWithPath: "/tmp/FeatherDownloads")
        let occupied = folder.appendingPathComponent("report.pdf")
        var allocator = DownloadDestinationAllocator { $0 == occupied }

        XCTAssertEqual(allocator.destination(in: folder, for: "report.pdf").lastPathComponent, "report 2.pdf")
        XCTAssertEqual(allocator.destination(in: folder, for: "").lastPathComponent, "Download")
    }
}
