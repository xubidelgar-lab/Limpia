import Foundation
import SwiftData

/// Lo que decides con cada foto o vídeo.
enum Veredicto: String, Codable, CaseIterable {
    case quedar
    case borrar
}

/// Una decisión tomada sobre un elemento de la galería.
/// Se guarda en local (SwiftData) y sobrevive a renovaciones y actualizaciones
/// mientras el Bundle ID no cambie.
@Model
final class Decision {
    @Attribute(.unique) var assetId: String
    var veredictoRaw: String
    var fecha: Date
    var bytes: Int64
    /// true cuando ya se ha borrado de verdad de la galería.
    var borrada: Bool

    init(assetId: String, veredicto: Veredicto, fecha: Date = .now, bytes: Int64, borrada: Bool = false) {
        self.assetId = assetId
        self.veredictoRaw = veredicto.rawValue
        self.fecha = fecha
        self.bytes = bytes
        self.borrada = borrada
    }

    var veredicto: Veredicto {
        get { Veredicto(rawValue: veredictoRaw) ?? .quedar }
        set { veredictoRaw = newValue.rawValue }
    }
}

/// Totales acumulados (una sola fila).
@Model
final class Estadisticas {
    var totalBorradas: Int
    var bytesLiberados: Int64

    init(totalBorradas: Int = 0, bytesLiberados: Int64 = 0) {
        self.totalBorradas = totalBorradas
        self.bytesLiberados = bytesLiberados
    }
}
