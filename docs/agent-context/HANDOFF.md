# HANDOFF — transferencia entre agentes

> Mantener corto. Historial en [WORKLOG](WORKLOG.md). Estado máquina en [agent-state.json](agent-state.json). Rutas relativas a la raíz del workspace `IA_FOTOS/`.

| Campo | Valor |
|---|---|
| Último agente | Claude Code (Opus 5.5) |
| Último checkpoint | 2026-12-02 17:50 -0500 |
| Agente activo | ninguno (handoff listo) |
| Repo/rama de trabajo | `repos/personas-flutter` @ `work/production-readiness-v1`; commits locales **sin push**: `4efc590` (HAL-011) y el commit de contexto que contiene este archivo |
| Tarea actual | Ninguna en curso. HAL-011 y HAL-013 completadas. Siguiente: HAL-001/HAL-002 (propietario) → HAL-003 (agente) |

## Lo último que se hizo (02-12-2026, Claude)

- **HAL-016 — teléfono del propietario (CPH2637, Android 16, serial terminado en …994H5X)**: tenía una build *intermedia* de Codex 1.0.0+21 instalada por adb el 01-12 (firma upload key, distinta del candidato). A petición del usuario se instaló como **actualización** (`adb install -r`, sin desinstalar, datos conservados) una **release local de prueba** del commit `78896a3` (código = `4efc590`, incluye HAL-011), `ANALYTICS_API_URL=https://halladin.cloud`, firma upload key `c0e32c9d…`, APK SHA-256 `55be2547…0bd317`. **No es el candidato AAB 21**: las pruebas en este teléfono no certifican ese AAB. Mismo versionCode 21 (no se cambió sin autorización). App abierta sin crashes.

- **HAL-011 completada** (`4efc590`): al elegir un álbum se abre el diálogo de periodo (iniciado por Codex el 01-12, interrumpido). El usuario confirmó el comportamiento el 02-12. Claude adaptó 2 tests y corrigió un defecto hallado en la verificación visual: con texto 200 % el aviso de periodo vacío/error quedaba fuera de la vista → ahora se desplaza a la vista (`Scrollable.ensureVisible`) + test de regresión (falla sin la corrección).
- Verificación visual en el paquete QA aislado `co.local.personas.qa.ui`, AVD `Halladin_Phase2_API36`, a 100 % y 200 % de fuente (restaurada a 1.0). No se tocó `co.local.personas` ni fotos privadas. Emulador apagado.
- **HAL-013 completada**: contexto movido y versionado en `repos/personas-flutter` (`AGENTS.md`, `CLAUDE.md`, `docs/agent-context/`). La raíz `IA_FOTOS/` tiene `AGENTS.md`/`CLAUDE.md` de acceso (sin versionar, el monorepo es histórico).

## Último punto verificable

- `./tools/flutter.sh analyze`: sin incidencias. `./tools/flutter.sh test`: **132 aprobadas / 1 omitida / 0 fallidas** (02-12 17:15).
- `git -C repos/personas-flutter status`: limpio tras los commits (verificar).
- AAB candidato 1.0.0+21 intacto (SHA re-verificado). **No incluye HAL-011.**

## Bloqueos

- HAL-001/002/004/005 dependen del propietario (Play Console, QA física, aprobación).
- Push de `work/production-readiness-v1`: no autorizado todavía.

## Próxima acción concreta

1. **Propietario**: decidir si sube el AAB 21 tal cual a Pruebas internas (recomendado: sí; HAL-011 no es bloqueante) o si prefiere una build 22 con HAL-011 (requiere confirmar versionCode 22, compilar release con la firma local y repetir `tools/verify_internal_candidate.py`).
2. **Agente**: cuando exista el JSON exportado de `FORMULARIO_QA.html`, ejecutar HAL-003 (analizarlo y abrir tareas por fallo crítico).
3. **Agente, si se autoriza**: `git push` de la rama de trabajo.

## Recomendaciones para el siguiente agente

- No repetir auditoría, los 72 benchmarks ni las pruebas backend sin cambios que lo justifiquen.
- No tocar los cambios sin confirmar del backend (`repos/personas-api-dashboard`) ni los del monorepo raíz.
- Para QA visual reutilizar `tools/android_ui_qa` (paquete aislado; comando `albums` deja un álbum sintético ya elegido → usar "Elegir periodo ▾"). En zsh no guardar `adb -s …` en una variable (no se separa en palabras); usar Python.
- Hay un `codex app-server` de VS Code en ejecución; no se detectaron escrituras suyas en Halladín desde 01-12 07:48.
