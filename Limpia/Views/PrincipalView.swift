import Photos
import SwiftUI

struct PrincipalView: View {
    let store: LimpiaStore
    @State private var lanzar: Veredicto?

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                if store.accesoLimitado {
                    Text("Solo ves las fotos que elegiste. Para verlas todas: Ajustes → Limpia → Fotos → Acceso completo.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }

                NavigationLink {
                    PapeleraView(store: store)
                } label: {
                    HStack {
                        Image(systemName: "trash")
                        Text("Para borrar: \(store.pendientes.count) · \(Cola.tamano(store.bytesPendientes))")
                            .monospacedDigit()
                        Image(systemName: "chevron.right").font(.caption)
                    }
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(.red.opacity(0.12), in: Capsule())
                    .foregroundStyle(.red)
                }

                ZStack {
                    if let siguiente = store.siguiente {
                        TarjetaView(asset: siguiente, reproducirVideo: false)
                            .scaleEffect(0.94)
                            .opacity(0.7)
                            .id("fondo-" + siguiente.localIdentifier)
                    }
                    if let actual = store.actual {
                        TarjetaDeslizable(asset: actual, lanzar: $lanzar) { veredicto in
                            store.decidir(veredicto)
                        }
                        .id(actual.localIdentifier)
                    } else if store.cargada {
                        terminado
                    } else {
                        ProgressView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                HStack(spacing: 28) {
                    boton("xmark", color: .red, grande: true) { lanzar = .borrar }
                        .accessibilityLabel("Borrar")
                    boton("arrow.uturn.backward", color: .gray, grande: false) {
                        withAnimation { store.deshacer() }
                    }
                    .disabled(!store.puedeDeshacer)
                    .opacity(store.puedeDeshacer ? 1 : 0.4)
                    .accessibilityLabel("Deshacer")
                    boton("heart.fill", color: .green, grande: true) { lanzar = .quedar }
                        .accessibilityLabel("Me la quedo")
                }
                .disabled(store.actual == nil && !store.puedeDeshacer)
            }
            .padding()
            .navigationTitle("Limpia")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        AjustesView(store: store)
                    } label: {
                        Image(systemName: "gearshape")
                    }
                    .accessibilityLabel("Ajustes")
                }
            }
            .sensoryFeedback(.impact(weight: .light), trigger: store.totalRevisadas)
        }
    }

    private var terminado: some View {
        ContentUnavailableView {
            Label("¡Todo revisado!", systemImage: "checkmark.seal.fill")
        } description: {
            Text(store.pendientes.isEmpty
                 ? "No quedan fotos por revisar."
                 : "Ve a \"Para borrar\" para borrar lo que has marcado.")
        }
    }

    private func boton(_ icono: String, color: Color, grande: Bool, accion: @escaping () -> Void) -> some View {
        Button(action: accion) {
            Image(systemName: icono)
                .font(.system(size: grande ? 28 : 20, weight: .bold))
                .frame(width: grande ? 68 : 50, height: grande ? 68 : 50)
                .foregroundStyle(color)
                .background(Circle().fill(Color(.secondarySystemBackground)))
                .shadow(color: .black.opacity(0.12), radius: 6, y: 3)
        }
        .buttonStyle(.plain)
    }
}
