import SwiftUI
import ReplayKit

struct BroadcastPicker: UIViewRepresentable {
    func makeUIView(context: Context) -> RPSystemBroadcastPickerView {
        let v = RPSystemBroadcastPickerView(frame: CGRect(x: 0, y: 0, width: 64, height: 64))
        v.preferredExtension = "com.bslq11.screencast.broadcast"
        v.showsMicrophoneButton = false
        return v
    }
    func updateUIView(_ uiView: RPSystemBroadcastPickerView, context: Context) {}
}

struct ContentView: View {
    @State private var captured = UIScreen.main.isCaptured
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    var body: some View {
        VStack(spacing: 20) {
            Text("ScreenCast 备用看屏").font(.title2).bold()
            Text(captured ? "正在广播" : "未广播").foregroundColor(captured ? .green : .secondary)
            BroadcastPicker().frame(width: 64, height: 64)
            Text("点上方按钮开始广播，选 ScreenCast。\n画面推到 \(CastConfig.host):\(CastConfig.port)，先在电脑跑 receiver.py。\n防截屏内容仍为空白，录屏状态可被检测。")
                .multilineTextAlignment(.center).font(.footnote).foregroundColor(.secondary)
        }.padding().onReceive(timer) { _ in captured = UIScreen.main.isCaptured }
    }
}
