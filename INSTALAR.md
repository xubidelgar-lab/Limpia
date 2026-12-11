# Instalar Limpia en tu iPhone (una sola vez)

Pasos comprobados con la documentación oficial de SideStore (diciembre de 2026):
[requisitos](https://docs.sidestore.io/docs/installation/prerequisites) · [instalación](https://docs.sidestore.io/docs/installation/install)

Vas a necesitar: el PC con Windows (64 bits), el iPhone con código de desbloqueo, el cable USB, Wi-Fi y tu **Apple ID secundario**. Si aún no lo tienes, créalo en https://account.apple.com (tienes que poder recibir el código de verificación).

## Parte A · En el PC (unos 15 minutos)

1. Instala **iTunes** desde la web de Apple: https://www.apple.com/itunes/download/win64 (si da problemas, usa la versión de la Microsoft Store).
2. Instala **iloader**: https://github.com/nab138/iloader/releases/latest/download/iloader-windows-x64.msi
3. Conecta el iPhone al PC con el cable. En el iPhone, pulsa **Confiar** y escribe tu código.
4. Abre **iloader** e inicia sesión con el **Apple ID secundario**. Ojo: la contraseña distingue entre mayúsculas y minúsculas.
5. Elige tu iPhone y pulsa **Install SideStore (Stable)**. Espera a que termine.

## Parte B · En el iPhone

6. Ve a **Ajustes → General → VPN y gestión de dispositivos**, toca tu Apple ID secundario, luego **Confiar** y luego **Permitir y reiniciar**, y escribe tu código.
7. Ve a **Ajustes → Privacidad y seguridad**, baja del todo y activa el **Modo desarrollador**. El iPhone se reinicia.
8. Instala **LocalDevVPN** desde la App Store: https://apps.apple.com/app/localdevvpn/id6755608044
9. Abre LocalDevVPN y pulsa **Connect**. Si te pide permiso para la VPN, pulsa **Permitir**.
10. Abre **SideStore** e inicia sesión con el **mismo Apple ID secundario**.
11. En **My Apps**, toca el contador **7 DAYS** que hay junto a SideStore. Si te pregunta por el certificado, pulsa **Yes / Refresh Now**.

Cuando acabes la Parte B, el PC ya no hace falta.

## Parte C · Instalar Limpia

12. En SideStore, ve a **Sources → +** y pega esta dirección:
    `https://raw.githubusercontent.com/xubidelgar-lab/Limpia/main/source.json`
13. Busca **Limpia** en la fuente y pulsa **Free / Install**, con LocalDevVPN conectada.
    (Otra forma: descarga `Limpia.ipa` desde https://github.com/xubidelgar-lab/Limpia/releases/latest, y en SideStore pulsa **My Apps → +** y elige el archivo.)
14. Abre Limpia y pulsa **Dar acceso a mis fotos → Permitir acceso completo**.

## Parte D · Que se renueve sola

La firma gratuita dura 7 días. SideStore intenta renovarla en segundo plano, pero para ir sobre seguro conviene crear una automatización en **Atajos**:

15. Abre **Atajos → Automatización → Nueva automatización → Hora del día**, por ejemplo a las 3:00, cada día, y elige **Ejecutar inmediatamente**.
16. Añade la acción para **conectar LocalDevVPN**. Si LocalDevVPN no tiene acción propia, usa la acción **Establecer VPN** en modo Conectar.
17. Añade la acción de SideStore **Refresh All Apps** (búscala escribiendo "SideStore").
18. Guárdala. Deja el iPhone con Wi-Fi.

Para comprobarlo: en SideStore → My Apps, el contador de días debe volver a 7 solo.
