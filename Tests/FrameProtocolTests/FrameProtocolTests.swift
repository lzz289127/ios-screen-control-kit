import XCTest
@testable import FrameProtocol
final class FrameProtocolTests: XCTestCase {
    func testRoundTrip() {
        let jpeg = Data([0xFF, 0xD8, 0xFF, 0xD9])
        let d = FrameProtocol.encode(width: 960, height: 2079, timestampMs: 123456789, jpeg: jpeg)
        XCTAssertEqual(d.count, FrameProtocol.headerSize + 4)
        let h = FrameProtocol.decodeHeader(d)
        XCTAssertEqual(h, .init(width: 960, height: 2079, timestampMs: 123456789, length: 4))
        XCTAssertEqual(Data(d.suffix(4)), jpeg)
    }
    func testRejectsGarbage() {
        XCTAssertNil(FrameProtocol.decodeHeader(Data(repeating: 0, count: 30)))
        XCTAssertNil(FrameProtocol.decodeHeader(Data([1, 2, 3])))
    }
}
