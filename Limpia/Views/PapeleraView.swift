import Photos
import SwiftUI

struct PapeleraView: View {
    let store: LimpiaStore
    @State private var borrando = false
    @State private var mensaje: String?
    @State private var error: String?

    private let columnas = [GridItem(.adaptive(minimum: 100), spacing: 4)]

    var body: some View {
        Group {
            if store.pendientes.isEmpty {
                ContentUnavailableView(
                    "Nada para borrar",
                    systemImage: "trash",
                    description: Text("Desliza fotos a la izquierda para marcarlas.")
                )
            } else {
                ScrollView {
                    Text("Toca una foto para salvarla.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.top, 8)
                    LazyVGrid(columns: columnas, spacing: 4) {
                        ForEach(store.pendientes) { decision in
                            MiniaturaView(assetId: decision.assetId)
                                .onTapGesture {
                                    withAnimation { store.salvar(decision) }
                                }
                        }
                    }
                    .padding(.horizontal, 4)
                }
                .safeAreaInset(edge: .bottom) {
                    Button {
                        Task { await borrar() }
                    } label: {
                        Label(
                            "Borrar todas (\(store.pendientes.count) · \(Cola.tamano(store.bytesPendientes)))",
                            systemImage: "trash.fill"
                        )
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
                    .controlSize(.large)
                    .disabled(borrando)
                    .padding()
                    .background(.bar)
                }
            }
        }
        .navigationTitle("Para borrar")
        .alert("Hecho", isPresented: Binding(get: { mensaje != nil }, set: { if !$0 { mensaje = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(mensaje ?? "")
        }
        .alert("No se pudo borrar", isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(error ?? "")
        }
    }

    private func borrar() async {
        borrando = true
        defer { borrando = false }
        do {
            let r = try await store.borrarPendientes()
            mensaje = "Has borrado \(r.cantidad) elementos (\(Cola.tamano(r.bytes))). Están en \"Eliminado recientemente\" de Fotos durante 30 días; vacíalo para liberar el espacio ya."
        } catch {
            let ns = error as NSError
            if ns.domain == PHPhotosErrorDomain && ns.code == PHPhotosError.Code.userCancelled.rawValue {
                return
            }
            self.error = error.localizedDescription
        }
    }
}

struct MiniaturaView: View {
    let assetId: String

    var body: some View {
        Group {
            if let asset = Galeria.asset(assetId) {
                AssetImagen(asset: asset, modo: .fill)
                    .overlay(alignment: .bottomTrailing) {
                        if asset.mediaType == .video {
                            Image(systemName: "video.fill")
                                .font(.caption2)
                                .foregroundStyle(.white)
                                .shadow(radius: 2)
                                .padding(5)
                        }
                    }
            } else {
                Color(.tertiarySystemFill)
                    .overlay(Image(systemName: "questionmark").foregroundStyle(.secondary))
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 6))
        .contentShape(Rectangle())
    }
}
