import ReplayKit
import Network
import CoreImage
import UIKit

final class SampleHandler: RPBroadcastSampleHandler {
    private var conn: NWConnection?
    private let queue = DispatchQueue(label: "cast.send")
    private var lastSent = Date.distantPast
    private var sending = false
    private let ci = CIContext(options: [.useSoftwareRenderer: false])

    override func broadcastStarted(withSetupInfo setupInfo: [String: NSObject]?) {
        let c = NWConnection(host: NWEndpoint.Host(CastConfig.host),
                             port: NWEndpoint.Port(rawValue: CastConfig.port)!,
                             using: .tcp)
        c.stateUpdateHandler = { [weak self] s in
            if case .failed = s { self?.finishBroadcastWithError(NSError(domain: "cast", code: 1, userInfo: [NSLocalizedDescriptionKey: "连接接收端失败，检查 IP/端口/同一网络"])) }
        }
        c.start(queue: queue); conn = c
    }
    override func broadcastFinished() { conn?.cancel(); conn = nil }

    override func processSampleBuffer(_ sampleBuffer: CMSampleBuffer, with sampleBufferType: RPSampleBufferType) {
        guard sampleBufferType == .video,
              Date().timeIntervalSince(lastSent) >= CastConfig.minFrameInterval,
              let pb = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        var image = CIImage(cvPixelBuffer: pb)
        let w = image.extent.width
        if w > CGFloat(CastConfig.maxWidth) {
            let s = CGFloat(CastConfig.maxWidth) / w
            image = image.transformed(by: CGAffineTransform(scaleX: s, y: s))
        }
        guard let jpeg = ci.jpegRepresentation(of: image, colorSpace: CGColorSpaceCreateDeviceRGB(),
                                               options: [kCGImageDestinationLossyCompressionQuality as CIImageRepresentationOption: CastConfig.jpegQuality])
        else { return }
        let frame = FrameProtocol.encode(width: Int(image.extent.width), height: Int(image.extent.height),
                                         timestampMs: UInt64(Date().timeIntervalSince1970 * 1000), jpeg: jpeg)
        queue.async { [weak self] in
            guard let self, !self.sending, let conn = self.conn else { return }
            self.sending = true; self.lastSent = Date()
            conn.send(content: frame, completion: .contentProcessed { _ in self.sending = false })
        }
    }
}
