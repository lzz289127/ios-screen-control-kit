import Foundation
/// 线协议：MSCF | ver(1) | w(2 BE) | h(2 BE) | tsMs(8 BE) | len(4 BE) | jpeg
public enum FrameProtocol {
    public static let magic: [UInt8] = [0x4D, 0x53, 0x43, 0x46] // MSCF
    public static let headerSize = 4 + 1 + 2 + 2 + 8 + 4
    public static func encode(width: Int, height: Int, timestampMs: UInt64, jpeg: Data) -> Data {
        var d = Data(magic)
        d.append(1)
        d.appendBE(UInt16(clamping: width)); d.appendBE(UInt16(clamping: height))
        d.appendBE(timestampMs); d.appendBE(UInt32(clamping: jpeg.count))
        d.append(jpeg); return d
    }
    public struct Header: Equatable {
        public let width: Int; public let height: Int
        public let timestampMs: UInt64; public let length: Int
    }
    public static func decodeHeader(_ d: Data) -> Header? {
        guard d.count >= headerSize, Array(d.prefix(4)) == magic, d[d.startIndex+4] == 1 else { return nil }
        let b = [UInt8](d.prefix(headerSize))
        func u16(_ i: Int) -> Int { Int(b[i]) << 8 | Int(b[i+1]) }
        var ts: UInt64 = 0; for i in 9..<17 { ts = ts << 8 | UInt64(b[i]) }
        var len: UInt32 = 0; for i in 17..<21 { len = len << 8 | UInt32(b[i]) }
        guard len > 0, len <= 20_000_000 else { return nil }
        return Header(width: u16(5), height: u16(7), timestampMs: ts, length: Int(len))
    }
}
extension Data {
    mutating func appendBE<T: FixedWidthInteger>(_ v: T) {
        var be = v.bigEndian
        Swift.withUnsafeBytes(of: &be) { append(contentsOf: $0) }
    }
}
