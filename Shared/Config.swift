import Foundation
/// 改这里再编译：接收端电脑的局域网/Tailscale IP 与端口。
/// 扩展与主 App 不共享沙盒，所以配置编译期写死，避免 App Groups 签名坑。
public enum CastConfig {
    public static let host = "192.168.1.100"
    public static let port: UInt16 = 9000
    public static let maxWidth = 960
    public static let jpegQuality = 0.6
    public static let minFrameInterval: TimeInterval = 0.2 // 5 fps，够 AI 看屏，省电省流量
}
