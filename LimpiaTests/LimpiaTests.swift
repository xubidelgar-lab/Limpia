import XCTest
@testable import Limpia

final class ColaTests: XCTestCase {
    func testSaltaLasRevisadas() {
        let ids = ["a", "b", "c", "d"]
        let i = Cola.siguienteIndice(desde: 0, total: ids.count, revisadas: ["a", "b"]) { ids[$0] }
        XCTAssertEqual(i, 2)
    }

    func testSinPendientesDevuelveNil() {
        let ids = ["a", "b"]
        XCTAssertNil(Cola.siguienteIndice(desde: 0, total: ids.count, revisadas: ["a", "b"]) { ids[$0] })
        XCTAssertNil(Cola.siguienteIndice(desde: 5, total: ids.count, revisadas: []) { ids[$0] })
    }

    func testDesdeNegativoEmpiezaEnCero() {
        let ids = ["a"]
        XCTAssertEqual(Cola.siguienteIndice(desde: -3, total: 1, revisadas: []) { ids[$0] }, 0)
    }

    func testTamanoLegible() {
        XCTAssertFalse(Cola.tamano(1_500_000).isEmpty)
    }
}

final class CopiaSeguridadTests: XCTestCase {
    private func entrada(_ id: String, _ v: Veredicto, _ segundos: TimeInterval) -> CopiaSeguridad.Entrada {
        .init(assetId: id, veredicto: v, fecha: Date(timeIntervalSince1970: segundos), bytes: 100, borrada: false)
    }

    func testIdaYVuelta() throws {
        let copia = CopiaSeguridad(
            exportada: Date(timeIntervalSince1970: 1_000),
            decisiones: [entrada("x", .borrar, 10), entrada("y", .quedar, 20)],
            totalBorradas: 3,
            bytesLiberados: 4_000
        )
        let data = try CopiaSeguridad.codificar(copia)
        XCTAssertEqual(try CopiaSeguridad.decodificar(data), copia)
    }

    func testVersionDesconocidaFalla() throws {
        var copia = CopiaSeguridad(exportada: .now, decisiones: [], totalBorradas: 0, bytesLiberados: 0)
        copia.version = 99
        let data = try CopiaSeguridad.codificar(copia)
        XCTAssertThrowsError(try CopiaSeguridad.decodificar(data))
    }

    func testCombinarGanaLaMasReciente() {
        let actuales = [entrada("a", .quedar, 100), entrada("b", .borrar, 50)]
        let importadas = [entrada("a", .borrar, 10), entrada("b", .quedar, 60), entrada("c", .borrar, 5)]
        let r = Dictionary(uniqueKeysWithValues: CopiaSeguridad.combinar(actuales: actuales, importadas: importadas).map { ($0.assetId, $0.veredicto) })
        XCTAssertEqual(r["a"], .quedar)
        XCTAssertEqual(r["b"], .quedar)
        XCTAssertEqual(r["c"], .borrar)
        XCTAssertEqual(r.count, 3)
    }
}
