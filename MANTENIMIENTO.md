# Chuleta de mantenimiento

**Ver cuántos días le quedan:** SideStore → My Apps (el número junto a cada app).

**Renovar a mano:** conecta LocalDevVPN, abre SideStore → My Apps y toca el contador de días. Tus datos no se pierden.

**Si una app caduca:** no se abre, pero no se borra. Haz "Renovar a mano" y vuelve a funcionar con todos sus datos.

**Actualizar Limpia:** Claude cambia el código, sube la versión y crea una etiqueta `vX.Y.Z`. GitHub compila y publica la nueva versión, y aparece en SideStore → My Apps → Update.

**Copia de seguridad:** Limpia → Ajustes → Exportar copia, y la guardas en Archivos o iCloud Drive. Para restaurarla: Ajustes → Importar copia.

**Si SideStore falla tras actualizar iOS:** puede que el *pairing file* haya caducado. Vuelve a conectar el iPhone al PC, abre iloader y regenera o instala el pairing file ([guía](https://docs.sidestore.io/docs/advanced/pairing-file)). Si aún falla, espera unos días a que SideStore se actualice.

**Si cambias de iPhone:** repite [INSTALAR.md](INSTALAR.md) en el nuevo, instala Limpia e importa tu copia. Ojo: las fotos tienen identificadores distintos en cada iPhone, así que puede que vuelvan a salir algunas ya revisadas.

**No cambies nunca** el Bundle ID `com.xuban.limpia`.
