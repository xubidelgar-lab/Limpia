import SwiftData
import SwiftUI

@main
struct LimpiaApp: App {
    private let container: ModelContainer
    @State private var store: LimpiaStore

    init() {
        do {
            container = try ModelContainer(for: Decision.self, Estadisticas.self)
        } catch {
            fatalError("No se pudo abrir la base de datos: \(error)")
        }
        _store = State(initialValue: LimpiaStore(context: container.mainContext))
    }

    var body: some Scene {
        WindowGroup {
            RaizView(store: store)
        }
        .modelContainer(container)
    }
}

struct RaizView: View {
    let store: LimpiaStore
    @Environment(\.scenePhase) private var fase

    var body: some View {
        Group {
            if store.tieneAcceso {
                PrincipalView(store: store)
            } else {
                BienvenidaView(store: store)
            }
        }
        .onChange(of: fase) { _, nueva in
            if nueva == .active { store.alVolver() }
        }
    }
}
