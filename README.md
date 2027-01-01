# iOS ScreenCast + WDA 备用套件

用途：以后需要 AI 看 iPhone/iPad 屏幕时备用。ReplayKit 广播看屏 + WebDriverAgent 控屏。
做不到 Skypro 的防截屏/防检测：防截屏内容仍空白，录屏与 WDA 合成触摸可被检测。

## 编译（GitHub Actions）
push 或手动触发 `build-ipa` workflow，产物 `ScreenCast-unsigned-ipa`（未签名 IPA + sha256）。
编译前先改 `Shared/Config.swift` 里的 `host` 为接收电脑的局域网/Tailscale IP。

## 使用
1. 电脑跑接收端：`python3 receiver/receiver.py`，浏览器开 http://127.0.0.1:9001/ 看最新帧，`latest.jpg` 同步落盘。
2. IPA 用自签工具签名安装，**必须保留 App Extensions**（BroadcastExtension），否则没有广播入口。
3. 打开 ScreenCast，点广播按钮选 ScreenCast 开始；停止在系统录屏状态里结束。
4. 控屏用现成 WDA：`python3 wda/check_wda.py <WDA.ipa>` 校验后自签，pymobiledevice3/Appium 启动，默认端口 8100。

## 限制
- 每次手动开广播；免费签名约 7 天过期需重签。
- 5fps、宽 960、JPEG：够 AI 看屏，不适合视频。
- 手机与接收电脑需同局域网或 Tailscale 互通；扩展直连 IP，不走 App Groups。
