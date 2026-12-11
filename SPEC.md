# SPEC: "Limpia", app nativa de iPhone para limpiar la galería

Estado: **aprobado** (11/12/2026) · 11/12/2026

## 1. Qué es

Una app personal (Swift/SwiftUI) que te va enseñando las fotos y vídeos de tu galería, de la más nueva a la más vieja. Deslizas a la **derecha para quedártela** y a la **izquierda para borrarla**. Las que marcas para borrar se borran **todas juntas al final** con una sola confirmación de iOS.

Se instala gratis con **SideStore** y se renueva sola. No pasa por la App Store ni por el programa de desarrollador de pago.

## 2. Datos básicos

| Cosa | Valor |
|---|---|
| Nombre | Limpia (provisional, se puede cambiar cuando quieras) |
| Bundle ID (fijo para siempre) | `com.xuban.limpia` |
| iPhone | iPhone 17 con iOS 26.5.1 |
| iOS mínimo | 26.0 |
| Idioma | Español |
| Diseño | Estilo normal de Apple, con modo oscuro automático |
| Ordenador | Windows. Se compila en GitHub Actions (macOS) |
| Repositorio | GitHub **público** en la cuenta `xubidelgar-lab` (compilación gratis y sin límite) |
| Firma | Apple ID **secundario** gratuito, con SideStore |

## 3. Funciones

### MVP (v1.0)
1. **Permiso de fotos.** La app pide acceso completo a la galería y, si lo deniegas, explica cómo darlo en Ajustes.
2. **Tarjetas deslizables.** Una foto o vídeo cada vez, de la más nueva a la más vieja. Los vídeos se reproducen en silencio. También hay botones ✕ y ♥ por si no quieres deslizar.
3. **Recordar lo revisado.** Las fotos que ya has decidido no vuelven a salir.
4. **Deshacer.** Un botón para anular el último deslizamiento.
5. **Contador de espacio.** Muestra cuántos MB o GB vas a liberar con lo marcado y cuánto llevas liberado en total.
6. **Pantalla "Para borrar".** Una cuadrícula con lo marcado, donde puedes quitar alguna foto. Con un botón de **Borrar todas**, iOS pide confirmar una sola vez y las fotos van a "Eliminado recientemente" (se pueden recuperar durante 30 días).
7. **Copia de seguridad.** Exportar e importar un JSON en la app Archivos con lo revisado y las estadísticas.

### Después (v1.x)
- Elegir un mes o un álbum para revisar solo eso.
- Detectar fotos duplicadas o muy parecidas.
- Recordatorio semanal con notificación local ("tienes 200 fotos sin revisar").
- Filtros: solo capturas de pantalla, solo vídeos, etc.

## 4. Pantallas
1. **Bienvenida y permiso**: solo se ve la primera vez.
2. **Principal**: la tarjeta, los botones ✕ / ↶ deshacer / ♥, el contador "Para borrar: 23 · 412 MB" y el acceso a la pantalla 3.
3. **Para borrar**: la cuadrícula y el botón rojo "Borrar todas".
4. **Ajustes**: estadísticas, exportar e importar la copia, y "volver a revisar todo".

## 5. Modelo de datos (SwiftData, local)
- `Decision`: `assetId` (identificador local de la foto), `tipo` (quedar/borrar), `fecha`, `bytes`.
- `Estadisticas`: `totalRevisadas`, `totalBorradas`, `bytesLiberados`.
- Las fotos **no se copian** a la app: se leen directamente de la galería (PhotoKit).

## 6. Decisiones técnicas
- SwiftUI + SwiftData + PhotoKit (`PHPhotoLibrary`, `PHCachingImageManager`) + AVKit para los vídeos.
- El borrado se hace por lotes con `PHAssetChangeRequest.deleteAssets` (una sola confirmación).
- Si usas Fotos de iCloud, las fotos que no están en el iPhone se descargan al verlas, y borrarlas también las borra de iCloud.
- El proyecto se define con XcodeGen (`project.yml`). Se compila sin firmar en GitHub Actions y genera un `.ipa` que SideStore firma.
- No usa nada que exija la cuenta de pago (ni iCloud, ni push, ni widgets en la v1).

## 7. Riesgos de la cuenta gratuita
- **La firma caduca cada 7 días.** SideStore la renueva solo por Wi-Fi, con la VPN local y una automatización de Atajos. Si un día falla, abres SideStore y pulsas Renovar, y no pierdes datos.
- **Máximo 3 apps por iPhone**, y SideStore cuenta como una. Si ya tienes otras apps instaladas así, te quedan menos huecos.
- **El Bundle ID no se cambia nunca.** Si se cambia, la app cuenta como nueva y se pierden sus datos.
- Las actualizaciones de iOS a veces rompen SideStore durante unos días, hasta que lo actualizan.
- El espacio "liberado" no se recupera de verdad hasta que vacías "Eliminado recientemente", o hasta que pasan 30 días.
- La copia de seguridad se basa en los identificadores de las fotos de este iPhone. Si cambias de móvil, puede que no reconozca qué fotos ya estaban revisadas.
