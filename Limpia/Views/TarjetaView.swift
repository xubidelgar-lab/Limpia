import AVFoundation
import Photos
import SwiftUI

/// Tarjeta que se puede arrastrar a izquierda (borrar) o derecha (quedar).
struct TarjetaDeslizable: View {
    let asset: PHAsset
    @Binding var lanzar: Veredicto?
    let alDecidir: (Veredicto) -> Void

    @State private var desplazamiento: CGSize = .zero
    @State private var saliendo = false
    private let umbral: CGFloat = 110

    var body: some View {
        GeometryReader { geo in
            TarjetaView(asset: asset, reproducirVideo: true)
                .overlay(alignment: .topLeading) {
                    Sello(texto: "ME LA QUEDO", color: .green)
                        .rotationEffect(.degrees(-12))
                        .opacity(Double(max(0, desplazamiento.width / umbral)))
                        .padding(24)
                }
                .overlay(alignment: .topTrailing) {
                    Sello(texto: "BORRAR", color: .red)
                        .rotationEffect(.degrees(12))
                        .opacity(Double(max(0, -desplazamiento.width / umbral)))
                        .padding(24)
                }
                .offset(desplazamiento)
                .rotationEffect(.degrees(Double(desplazamiento.width / 18)), anchor: .bottom)
                .gesture(
                    DragGesture()
                        .onChanged { valor in
                            guard !saliendo else { return }
                            desplazamiento = valor.translation
                        }
                        .onEnded { valor in
                            guard !saliendo else { return }
                            let x = valor.translation.width
                            let previsto = valor.predictedEndTranslation.width
                            if x > umbral || previsto > umbral * 2.5 {
                                salir(.quedar, ancho: geo.size.width)
                            } else if x < -umbral || previsto < -umbral * 2.5 {
                                salir(.borrar, ancho: geo.size.width)
                            } else {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    desplazamiento = .zero
                                }
                            }
                        }
                )
                .onChange(of: lanzar) { _, nuevo in
                    guard let nuevo else { return }
                    lanzar = nil
                    salir(nuevo, ancho: geo.size.width)
                }
        }
    }

    private func salir(_ veredicto: Veredicto, ancho: CGFloat) {
        guard !saliendo else { return }
        saliendo = true
        let destino = (veredicto == .quedar ? 1.0 : -1.0) * ancho * 1.6
        withAnimation(.easeIn(duration: 0.22)) {
            desplazamiento = CGSize(width: destino, height: desplazamiento.height + 40)
        } completion: {
            alDecidir(veredicto)
        }
    }
}

struct Sello: View {
    let texto: String
    let color: Color

    var body: some View {
        Text(texto)
            .font(.title2.weight(.heavy))
            .foregroundStyle(color)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(color, lineWidth: 4))
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 10))
    }
}

/// Muestra una foto o vídeo en formato tarjeta, con su fecha.
struct TarjetaView: View {
    let asset: PHAsset
    let reproducirVideo: Bool

    var body: some View {
        ZStack {
            Color(.secondarySystemBackground)
            if asset.mediaType == .video && reproducirVideo {
                VideoAssetView(asset: asset)
            } else {
                AssetImagen(asset: asset, modo: .fit)
            }
        }
        .overlay(alignment: .bottomLeading) {
            HStack(spacing: 6) {
                if asset.mediaType == .video {
                    Image(systemName: "video.fill")
                    Text(Self.duracion(asset.duration))
                }
                if let fecha = asset.creationDate {
                    Text(fecha.formatted(date: .long, time: .omitted))
                }
            }
            .font(.footnote.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(.ultraThinMaterial, in: Capsule())
            .padding(14)
        }
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: .black.opacity(0.15), radius: 10, y: 4)
    }

    static func duracion(_ segundos: TimeInterval) -> String {
        let s = Int(segundos.rounded())
        return String(format: "%d:%02d", s / 60, s % 60)
    }
}

/// Carga una imagen de la galería al tamaño que ocupa en pantalla.
struct AssetImagen: View {
    let asset: PHAsset
    var modo: ContentMode = .fit

    @Environment(\.displayScale) private var escala
    @State private var imagen: UIImage?
    @State private var peticion: PHImageRequestID?

    var body: some View {
        GeometryReader { geo in
            ZStack {
                if let imagen {
                    Image(uiImage: imagen)
                        .resizable()
                        .aspectRatio(contentMode: modo)
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                } else {
                    ProgressView()
                        .frame(width: geo.size.width, height: geo.size.height)
                }
            }
            .task(id: "\(asset.localIdentifier)-\(Int(geo.size.width))x\(Int(geo.size.height))") {
                cargar(tamano: geo.size)
            }
        }
        .onDisappear { cancelar() }
    }

    private func cargar(tamano: CGSize) {
        cancelar()
        guard tamano.width > 1, tamano.height > 1 else { return }
        let opciones = PHImageRequestOptions()
        opciones.deliveryMode = .opportunistic
        opciones.resizeMode = .fast
        opciones.isNetworkAccessAllowed = true
        let objetivo = CGSize(width: tamano.width * escala, height: tamano.height * escala)
        peticion = Galeria.imagenes.requestImage(
            for: asset,
            targetSize: objetivo,
            contentMode: modo == .fit ? .aspectFit : .aspectFill,
            options: opciones
        ) { resultado, _ in
            guard let resultado else { return }
            DispatchQueue.main.async { imagen = resultado }
        }
    }

    private func cancelar() {
        if let peticion { Galeria.imagenes.cancelImageRequest(peticion) }
        peticion = nil
    }
}

/// Reproduce un vídeo de la galería en bucle y sin sonido (toca para activar el sonido).
struct VideoAssetView: View {
    let asset: PHAsset
    @State private var reproductor = ReproductorEnBucle()

    var body: some View {
        ZStack {
            AssetImagen(asset: asset, modo: .fit)
            CapaVideo(player: reproductor.player)
                .opacity(reproductor.listo ? 1 : 0)
        }
        .overlay(alignment: .bottomTrailing) {
            Image(systemName: reproductor.silenciado ? "speaker.slash.fill" : "speaker.wave.2.fill")
                .font(.footnote.weight(.semibold))
                .padding(8)
                .background(.ultraThinMaterial, in: Circle())
                .padding(14)
        }
        .contentShape(Rectangle())
        .onTapGesture { reproductor.alternarSonido() }
        .task(id: asset.localIdentifier) { reproductor.cargar(asset) }
        .onDisappear { reproductor.parar() }
    }
}

@MainActor
@Observable
final class ReproductorEnBucle {
    let player = AVQueuePlayer()
    private var bucle: AVPlayerLooper?
    private(set) var listo = false
    private(set) var silenciado = true

    init() { player.isMuted = true }

    func cargar(_ asset: PHAsset) {
        let opciones = PHVideoRequestOptions()
        opciones.isNetworkAccessAllowed = true
        opciones.deliveryMode = .automatic
        Galeria.imagenes.requestPlayerItem(forVideo: asset, options: opciones) { item, _ in
            guard let item else { return }
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                self.bucle = AVPlayerLooper(player: self.player, templateItem: item)
                self.player.play()
                self.listo = true
            }
        }
    }

    func alternarSonido() {
        silenciado.toggle()
        player.isMuted = silenciado
    }

    func parar() {
        player.pause()
        bucle?.disableLooping()
        bucle = nil
        player.removeAllItems()
        listo = false
    }
}

/// Capa de vídeo sin controles (para que no interfiera con el deslizamiento).
struct CapaVideo: UIViewRepresentable {
    let player: AVPlayer

    func makeUIView(context: Context) -> VistaReproductor {
        let vista = VistaReproductor()
        vista.capa.player = player
        vista.capa.videoGravity = .resizeAspect
        return vista
    }

    func updateUIView(_ vista: VistaReproductor, context: Context) {
        vista.capa.player = player
    }

    final class VistaReproductor: UIView {
        override class var layerClass: AnyClass { AVPlayerLayer.self }
        var capa: AVPlayerLayer { layer as! AVPlayerLayer }
    }
}
