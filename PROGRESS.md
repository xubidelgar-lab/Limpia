# PROGRESS

**Fase actual:** 1 · Preparar el entorno de compilación (terminada, esperando OK)

## Hecho
- Fase 0: SPEC.md aprobado (11/12/2026).
- Fase 1: repo público `xubidelgar-lab/limpia` creado, con .gitignore, README.md y PROGRESS.md.

## Pendiente
- Fase 2: esqueleto (XcodeGen, SwiftData, workflow de Actions que genera el .ipa).
- Fases 3 a 6.

## Decisiones
- Bundle ID fijo: `com.xuban.limpia`. iOS mínimo 26.0.
- Sin Mac: se compila en GitHub Actions (`macos-latest`), repo público (minutos gratis).
- Firma con Apple ID secundario mediante SideStore.
