import Photos
import UIKit

/// Acceso a la galería (PhotoKit).
enum Galeria {
    static let imagenes = PHCachingImageManager()

    /// Todas las fotos y vídeos, de la más nueva a la más vieja.
    static func todo() -> PHFetchResult<PHAsset> {
        let opciones = PHFetchOptions()
        opciones.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        opciones.predicate = NSPredicate(
            format: "mediaType == %d OR mediaType == %d",
            PHAssetMediaType.image.rawValue, PHAssetMediaType.video.rawValue
        )
        return PHAsset.fetchAssets(with: opciones)
    }

    static func asset(_ id: String) -> PHAsset? {
        PHAsset.fetchAssets(withLocalIdentifiers: [id], options: nil).firstObject
    }

    /// Tamaño aproximado en disco (suma de todos sus recursos: foto, vídeo de Live Photo, etc.).
    static func tamano(de asset: PHAsset) -> Int64 {
        PHAssetResource.assetResources(for: asset).reduce(Int64(0)) { total, recurso in
            total + ((recurso.value(forKey: "fileSize") as? NSNumber)?.int64Value ?? 0)
        }
    }
}
