import Foundation

/// Formato JSON de la copia de seguridad (exportar / importar en la app Archivos).
struct CopiaSeguridad: Codable, Equatable {
    struct Entrada: Codable, Equatable {
        var assetId: String
        var veredicto: Veredicto
        var fecha: Date
        var bytes: Int64
        var borrada: Bool
    }

    var version: Int = 1
    var exportada: Date
    var decisiones: [Entrada]
    var totalBorradas: Int
    var bytesLiberados: Int64

    static func codificar(_ copia: CopiaSeguridad) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(copia)
    }

    static func decodificar(_ data: Data) throws -> CopiaSeguridad {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let copia = try decoder.decode(CopiaSeguridad.self, from: data)
        guard copia.version == 1 else { throw ErrorCopia.versionDesconocida(copia.version) }
        return copia
    }

    /// Combina las decisiones actuales con las de la copia.
    /// Si el mismo elemento aparece en las dos, gana la decisión más reciente.
    static func combinar(actuales: [Entrada], importadas: [Entrada]) -> [Entrada] {
        var porId: [String: Entrada] = [:]
        for e in actuales { porId[e.assetId] = e }
        for e in importadas {
            if let existente = porId[e.assetId], existente.fecha >= e.fecha { continue }
            porId[e.assetId] = e
        }
        return porId.values.sorted { $0.fecha > $1.fecha }
    }
}

enum ErrorCopia: LocalizedError {
    case versionDesconocida(Int)

    var errorDescription: String? {
        switch self {
        case .versionDesconocida(let v):
            return "Esta copia es de una versión (\(v)) que la app no sabe leer."
        }
    }
}
