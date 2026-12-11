import Foundation

/// Lógica pura para recorrer la galería saltándose lo ya revisado.
enum Cola {
    /// Devuelve el primer índice >= `desde` cuyo id no esté en `revisadas`, o nil si no queda ninguno.
    static func siguienteIndice(desde: Int, total: Int, revisadas: Set<String>, id: (Int) -> String) -> Int? {
        var i = max(0, desde)
        while i < total {
            if !revisadas.contains(id(i)) { return i }
            i += 1
        }
        return nil
    }

    /// Texto legible para un tamaño en bytes ("412 MB", "1,2 GB").
    static func tamano(_ bytes: Int64) -> String {
        let f = ByteCountFormatter()
        f.allowedUnits = [.useKB, .useMB, .useGB]
        f.countStyle = .file
        return f.string(fromByteCount: bytes)
    }
}
