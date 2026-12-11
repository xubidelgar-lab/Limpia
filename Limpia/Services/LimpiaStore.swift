import Foundation
import Observation
import Photos
import SwiftData

/// Estado de la app: qué foto toca, lo marcado para borrar, estadísticas y copias de seguridad.
@MainActor
@Observable
final class LimpiaStore {
    private let context: ModelContext

    private(set) var estadoPermiso: PHAuthorizationStatus
    private(set) var cargada = false
    private(set) var actual: PHAsset?
    private(set) var siguiente: PHAsset?
    private(set) var pendientes: [Decision] = []
    private(set) var stats: Estadisticas
    private(set) var totalRevisadas = 0

    private var fetch: PHFetchResult<PHAsset>?
    private var indiceActual: Int?
    private var revisadas: Set<String> = []
    private var historial: [String] = []

    var tieneAcceso: Bool { estadoPermiso == .authorized || estadoPermiso == .limited }
    var accesoLimitado: Bool { estadoPermiso == .limited }
    var puedeDeshacer: Bool { !historial.isEmpty }
    var bytesPendientes: Int64 { pendientes.reduce(0) { $0 + $1.bytes } }
    var totalElementos: Int { fetch?.count ?? 0 }

    init(context: ModelContext) {
        self.context = context
        self.estadoPermiso = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        if let existentes = try? context.fetch(FetchDescriptor<Estadisticas>()), let primera = existentes.first {
            self.stats = primera
        } else {
            let nuevas = Estadisticas()
            context.insert(nuevas)
            self.stats = nuevas
        }
        cargarDecisiones()
        if tieneAcceso { cargarGaleria() }
    }

    // MARK: Permisos

    func pedirPermiso() async {
        estadoPermiso = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
        if tieneAcceso { cargarGaleria() }
    }

    /// Se llama al volver a la app: comprueba el permiso y recoge fotos nuevas.
    func alVolver() {
        estadoPermiso = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        if tieneAcceso { cargarGaleria() }
    }

    // MARK: Recorrido

    func cargarGaleria() {
        fetch = Galeria.todo()
        cargada = true
        avanzar(desde: 0)
    }

    private func avanzar(desde: Int) {
        guard let fetch else { return }
        let ids = { (i: Int) in fetch.object(at: i).localIdentifier }
        indiceActual = Cola.siguienteIndice(desde: desde, total: fetch.count, revisadas: revisadas, id: ids)
        actual = indiceActual.map { fetch.object(at: $0) }
        if let i = indiceActual,
           let j = Cola.siguienteIndice(desde: i + 1, total: fetch.count, revisadas: revisadas, id: ids) {
            siguiente = fetch.object(at: j)
        } else {
            siguiente = nil
        }
    }

    func decidir(_ veredicto: Veredicto) {
        guard let asset = actual, let indice = indiceActual else { return }
        let id = asset.localIdentifier
        let bytes = Galeria.tamano(de: asset)
        if let existente = buscar(id) {
            existente.veredicto = veredicto
            existente.fecha = .now
            existente.bytes = bytes
            existente.borrada = false
        } else {
            context.insert(Decision(assetId: id, veredicto: veredicto, bytes: bytes))
        }
        guardar()
        revisadas.insert(id)
        totalRevisadas = revisadas.count
        historial.append(id)
        if historial.count > 50 { historial.removeFirst() }
        recargarPendientes()
        avanzar(desde: indice + 1)
    }

    func deshacer() {
        guard let id = historial.popLast() else { return }
        if let decision = buscar(id) {
            context.delete(decision)
            guardar()
        }
        revisadas.remove(id)
        totalRevisadas = revisadas.count
        recargarPendientes()
        var desde = 0
        if let fetch, let asset = Galeria.asset(id) {
            let i = fetch.index(of: asset)
            if i != NSNotFound { desde = i }
        }
        avanzar(desde: desde)
    }

    // MARK: Para borrar

    /// Quita una foto de la lista de "Para borrar" (pasa a "me la quedo").
    func salvar(_ decision: Decision) {
        decision.veredicto = .quedar
        decision.fecha = .now
        guardar()
        recargarPendientes()
    }

    /// Borra de la galería todo lo marcado. iOS pide una sola confirmación.
    /// Devuelve cuántos elementos y bytes se han borrado.
    @discardableResult
    func borrarPendientes() async throws -> (cantidad: Int, bytes: Int64) {
        let lista = pendientes
        guard !lista.isEmpty else { return (0, 0) }
        let resultado = PHAsset.fetchAssets(withLocalIdentifiers: lista.map(\.assetId), options: nil)
        var encontrados: [PHAsset] = []
        resultado.enumerateObjects { asset, _, _ in encontrados.append(asset) }
        let idsEncontrados = Set(encontrados.map(\.localIdentifier))

        if !encontrados.isEmpty {
            let aBorrar = encontrados as NSArray
            try await PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.deleteAssets(aBorrar)
            }
        }

        var cantidad = 0
        var bytes: Int64 = 0
        for decision in lista {
            decision.borrada = true
            if idsEncontrados.contains(decision.assetId) {
                cantidad += 1
                bytes += decision.bytes
            }
        }
        stats.totalBorradas += cantidad
        stats.bytesLiberados += bytes
        guardar()
        historial.removeAll()
        recargarPendientes()
        cargarGaleria()
        return (cantidad, bytes)
    }

    // MARK: Ajustes

    /// Olvida las fotos marcadas como "me la quedo" para volver a verlas. Lo marcado para borrar se mantiene.
    func volverARevisarTodo() {
        let quedar = Veredicto.quedar.rawValue
        try? context.delete(model: Decision.self, where: #Predicate { $0.veredictoRaw == quedar && $0.borrada == false })
        guardar()
        historial.removeAll()
        cargarDecisiones()
        avanzar(desde: 0)
    }

    func exportar() throws -> Data {
        let todas = (try? context.fetch(FetchDescriptor<Decision>())) ?? []
        let copia = CopiaSeguridad(
            exportada: .now,
            decisiones: todas.map(Self.entrada),
            totalBorradas: stats.totalBorradas,
            bytesLiberados: stats.bytesLiberados
        )
        return try CopiaSeguridad.codificar(copia)
    }

    /// Importa una copia y la combina con lo que ya hay. Devuelve cuántas decisiones contiene.
    @discardableResult
    func importar(_ data: Data) throws -> Int {
        let copia = try CopiaSeguridad.decodificar(data)
        let actuales = ((try? context.fetch(FetchDescriptor<Decision>())) ?? []).map(Self.entrada)
        let combinadas = CopiaSeguridad.combinar(actuales: actuales, importadas: copia.decisiones)
        for e in combinadas {
            if let d = buscar(e.assetId) {
                d.veredicto = e.veredicto
                d.fecha = e.fecha
                d.bytes = e.bytes
                d.borrada = e.borrada
            } else {
                context.insert(Decision(assetId: e.assetId, veredicto: e.veredicto, fecha: e.fecha, bytes: e.bytes, borrada: e.borrada))
            }
        }
        stats.totalBorradas = max(stats.totalBorradas, copia.totalBorradas)
        stats.bytesLiberados = max(stats.bytesLiberados, copia.bytesLiberados)
        guardar()
        historial.removeAll()
        cargarDecisiones()
        avanzar(desde: 0)
        return copia.decisiones.count
    }

    // MARK: Persistencia

    private static func entrada(_ d: Decision) -> CopiaSeguridad.Entrada {
        .init(assetId: d.assetId, veredicto: d.veredicto, fecha: d.fecha, bytes: d.bytes, borrada: d.borrada)
    }

    private func buscar(_ id: String) -> Decision? {
        var descriptor = FetchDescriptor<Decision>(predicate: #Predicate { $0.assetId == id })
        descriptor.fetchLimit = 1
        return try? context.fetch(descriptor).first
    }

    private func cargarDecisiones() {
        let todas = (try? context.fetch(FetchDescriptor<Decision>())) ?? []
        revisadas = Set(todas.map(\.assetId))
        totalRevisadas = revisadas.count
        recargarPendientes()
    }

    private func recargarPendientes() {
        let borrar = Veredicto.borrar.rawValue
        let descriptor = FetchDescriptor<Decision>(
            predicate: #Predicate { $0.veredictoRaw == borrar && $0.borrada == false },
            sortBy: [SortDescriptor(\.fecha, order: .reverse)]
        )
        pendientes = (try? context.fetch(descriptor)) ?? []
    }

    private func guardar() {
        do { try context.save() } catch { print("Error guardando: \(error)") }
    }
}
