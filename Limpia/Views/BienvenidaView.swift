import Photos
import SwiftUI

struct BienvenidaView: View {
    let store: LimpiaStore
    @Environment(\.openURL) private var openURL

    private var denegado: Bool {
        store.estadoPermiso == .denied || store.estadoPermiso == .restricted
    }

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "sparkles.rectangle.stack")
                .font(.system(size: 72))
                .foregroundStyle(.tint)
            Text("Limpia tu galería")
                .font(.largeTitle.bold())
            VStack(alignment: .leading, spacing: 12) {
                Label("Desliza a la **derecha** para quedártela", systemImage: "hand.point.right")
                Label("Desliza a la **izquierda** para borrarla", systemImage: "hand.point.left")
                Label("Al final borras todo junto, con una sola confirmación", systemImage: "trash")
            }
            .font(.body)
            .padding(.horizontal)
            Spacer()
            if denegado {
                Text("No tengo permiso para ver tus fotos. Actívalo en Ajustes → Limpia → Fotos → Acceso completo.")
                    .font(.footnote)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                Button("Abrir Ajustes") {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            } else {
                Button("Dar acceso a mis fotos") {
                    Task { await store.pedirPermiso() }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                Text("Elige **Permitir acceso completo** para que pueda revisar toda la galería.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(32)
    }
}
