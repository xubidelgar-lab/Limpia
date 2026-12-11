import SwiftUI
import UniformTypeIdentifiers

struct AjustesView: View {
    let store: LimpiaStore

    @State private var exportando = false
    @State private var importando = false
    @State private var documento = DocumentoJSON(data: Data())
    @State private var confirmarReinicio = false
    @State private var aviso: String?

    private var version: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?"
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "?"
        return "\(v) (\(b))"
    }

    var body: some View {
        Form {
            Section("Resumen") {
                LabeledContent("Revisadas", value: "\(store.totalRevisadas)")
                LabeledContent("En la galería", value: "\(store.totalElementos)")
                LabeledContent("Para borrar", value: "\(store.pendientes.count) · \(Cola.tamano(store.bytesPendientes))")
                LabeledContent("Borradas en total", value: "\(store.stats.totalBorradas)")
                LabeledContent("Espacio liberado", value: Cola.tamano(store.stats.bytesLiberados))
            }

            Section {
                Button {
                    do {
                        documento = DocumentoJSON(data: try store.exportar())
                        exportando = true
                    } catch {
                        aviso = "No se pudo crear la copia: \(error.localizedDescription)"
                    }
                } label: {
                    Label("Exportar copia de seguridad", systemImage: "square.and.arrow.up")
                }
                Button {
                    importando = true
                } label: {
                    Label("Importar copia de seguridad", systemImage: "square.and.arrow.down")
                }
            } header: {
                Text("Copia de seguridad")
            } footer: {
                Text("Guarda un archivo en la app Archivos con lo que ya has revisado y tus estadísticas.")
            }

            Section {
                Button("Volver a revisar todo", role: .destructive) {
                    confirmarReinicio = true
                }
            } footer: {
                Text("Vuelven a salir las fotos que marcaste como \"me la quedo\". Lo marcado para borrar no cambia.")
            }

            Section("Acerca de") {
                LabeledContent("Versión", value: version)
                Text("Lo que borras va a \"Eliminado recientemente\" en Fotos y se puede recuperar durante 30 días.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Ajustes")
        .fileExporter(
            isPresented: $exportando,
            document: documento,
            contentType: .json,
            defaultFilename: "Limpia-copia-\(Date.now.formatted(.iso8601.year().month().day()))"
        ) { resultado in
            if case .success = resultado { aviso = "Copia guardada." }
        }
        .fileImporter(isPresented: $importando, allowedContentTypes: [.json]) { resultado in
            switch resultado {
            case .success(let url):
                let acceso = url.startAccessingSecurityScopedResource()
                defer { if acceso { url.stopAccessingSecurityScopedResource() } }
                do {
                    let n = try store.importar(try Data(contentsOf: url))
                    aviso = "Copia importada (\(n) decisiones)."
                } catch {
                    aviso = "No se pudo importar: \(error.localizedDescription)"
                }
            case .failure(let error):
                aviso = "No se pudo abrir el archivo: \(error.localizedDescription)"
            }
        }
        .confirmationDialog("¿Volver a revisar todo?", isPresented: $confirmarReinicio, titleVisibility: .visible) {
            Button("Sí, volver a empezar", role: .destructive) { store.volverARevisarTodo() }
        }
        .alert(aviso ?? "", isPresented: Binding(get: { aviso != nil }, set: { if !$0 { aviso = nil } })) {
            Button("OK", role: .cancel) {}
        }
    }
}

struct DocumentoJSON: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    var data: Data

    init(data: Data) { self.data = data }

    init(configuration: ReadConfiguration) throws {
        data = configuration.file.regularFileContents ?? Data()
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}
