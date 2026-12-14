import SwiftUI
import GoogleCast
@main struct EnglishUnlockCastApp: App {
    init() {
        let appID = "REPLACE_WITH_REGISTERED_RECEIVER_ID"
        let options = GCKCastOptions(discoveryCriteria: GCKDiscoveryCriteria(applicationID: appID))
        GCKCastContext.setSharedInstanceWith(options)
    }
    var body: some Scene { WindowGroup { LessonScreen() } }
}
struct CastButton: UIViewRepresentable {
    func makeUIView(context: Context) -> GCKUICastButton { GCKUICastButton(frame: .zero) }
    func updateUIView(_ uiView: GCKUICastButton, context: Context) {}
}
struct LessonScreen: View {
    @State private var english = "I'll do it straight away."
    @State private var portuguese = "Vou fazer isso imediatamente."
    @State private var explanation = "Straight away = imediatamente."
    @State private var status = ""
    var body: some View {
        NavigationStack {
            Form {
                Section("Aula para a TV") {
                    TextField("Inglês", text: $english)
                    TextField("Português", text: $portuguese)
                    TextField("Explicação", text: $explanation)
                    Button("Enviar aula") {
                        guard let session = GCKCastContext.sharedInstance().sessionManager.currentCastSession else { status = "Conecte um Chromecast primeiro."; return }
                        let channel = GCKCastChannel(namespace: "urn:x-cast:com.englishunlock.lesson")
                        guard session.add(channel) else { status = "Canal indisponível."; return }
                        guard let data = try? JSONSerialization.data(withJSONObject: ["english":english,"portuguese":portuguese,"explanation":explanation]), let message = String(data:data,encoding:.utf8) else { return }
                        var error: GCKError?
                        channel.sendTextMessage(message, error: &error)
                        status = error == nil ? "Mensagem solicitada; confira a TV." : "Falha ao enviar."
                    }
                    Text(status)
                }
                Link("Abrir English Unlock web", destination: URL(string:"https://makalystereiss-star.github.io/english-unlock./")!)
            }.navigationTitle("English Unlock Cast").toolbar { ToolbarItem(placement: .topBarTrailing) { CastButton().frame(width:44,height:44) } }
        }
    }
}