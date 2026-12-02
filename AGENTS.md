# AGENTS.md — Halladín (punto de entrada común Codex / Claude Code)

Este archivo es obligatorio para cualquier agente (Codex, Claude Code u otro) que trabaje en Halladín. Vive versionado en `repos/personas-flutter/AGENTS.md`; la raíz del workspace `IA_FOTOS/` tiene un `AGENTS.md`/`CLAUDE.md` de acceso que apunta aquí. El contexto vivo está en [docs/agent-context/](docs/agent-context/). Las conversaciones no son fuente de verdad: el repositorio y sus evidencias sí.

**Convención de rutas:** en `docs/agent-context/` y en la sección 1, las rutas son relativas a la raíz del workspace `IA_FOTOS/` (por ejemplo `repos/personas-flutter/flutter_app/...`), porque el contexto abarca también el backend. Los enlaces markdown de este archivo son relativos a este repo.

## 1. Mapa del workspace (leer antes de tocar nada)

| Ruta | Qué es | Estado |
|---|---|---|
| `repos/personas-flutter/` | **Repo activo de la app** (Flutter + motor Android Kotlin + iOS Swift). Git propio, remoto `ChristianGuan/personas-flutter`, rama de trabajo `work/production-readiness-v1` | Fuente de verdad del producto |
| `repos/personas-api-dashboard/` | **Repo activo de API (NestJS/PostgreSQL) y dashboard**. Git propio, misma rama de trabajo | Contiene cambios del usuario sin confirmar: no tocarlos |
| `./` (raíz `IA_FOTOS`) | Monorepo histórico (`busqueda_fotos_app`), rama `work/analytics-integration`, ~95 cambios sin confirmar anteriores a la separación de repos | **Histórico**. No incorporar, no limpiar, no revertir. Solo aloja `.tooling/flutter` y los accesos `AGENTS.md`/`CLAUDE.md` (sin versionar) |
| `.tooling/flutter` | SDK Flutter 3.47.7 compartido | Usar con `PERSONAS_FLUTTER_SDK` |
| `lanzamiento-startup/` | Guía de lanzamiento (oct-2026) | Referencia; el estado vigente está en `repos/personas-flutter/docs/production-readiness/` |

`~/Desktop/IA_FOTOS` es un enlace simbólico a la raíz del workspace (`/Volumes/ADATA SC610/Archivos/Escritorio/IA_FOTOS`).

## 2. Protocolo de inicio de sesión (obligatorio)

1. Leer este archivo.
2. Leer [HANDOFF.md](docs/agent-context/HANDOFF.md) y [agent-state.json](docs/agent-context/agent-state.json).
3. Leer [CURRENT_STATE.md](docs/agent-context/CURRENT_STATE.md) y, según la tarea, DECISIONS / PRODUCT_REQUIREMENTS / KNOWN_ISSUES.
4. Desde la raíz del workspace, en **cada** repo afectado: `git branch --show-current`, `git log --oneline -5`, `git status --short`.
5. Comparar con `git` del HANDOFF. Si hay cambios posteriores al último checkpoint (fechas de archivos más recientes que `handoff.updatedAt`), tratarlos como trabajo de otro agente interrumpido: **inspeccionar, no revertir**, y registrar la recuperación en WORKLOG.
6. Comprobar que `activeAgent` en agent-state.json sea `null` o tú mismo. Si es otro agente y su `updatedAt` tiene menos de 2 horas, **preguntar al usuario** antes de editar. (El JSON no es un bloqueo real; es una señal.)
7. Marcar `activeAgent` con tu nombre y `status: IN_PROGRESS` antes de modificar código.
8. Continuar desde la "Próxima acción" del HANDOFF.

## 3. Checkpoints (crítico: cualquier agente puede quedarse sin cuota)

Actualizar HANDOFF.md + agent-state.json (y WORKLOG.md con una línea):
- antes de un cambio importante o de un proceso largo (build, benchmark, emulador);
- tras cada subtarea, tras ejecutar pruebas, al decidir algo de arquitectura, al hallar un error importante o un bloqueo;
- al terminar.

Cada checkpoint dice: qué se hizo, qué falta, qué se verificó (comando + resultado real) y la siguiente acción concreta. HANDOFF corto; el detalle va a WORKLOG / TEST_STATUS / DECISIONS.

## 4. Protocolo de cierre / transferencia

1. Ejecutar las pruebas pertinentes y registrar resultados reales en TEST_STATUS.md.
2. Actualizar BACKLOG.md (estado de la tarea), HANDOFF.md, agent-state.json (`lastAgent`, `activeAgent: null`, `handoff.ready: true`), WORKLOG.md.
3. Listar archivos modificados y si están confirmados o no.
4. Detener procesos propios (emuladores, Gradle, servidores) o documentar los que quedan vivos.

**Interrupción inesperada** (el agente anterior no cerró): asumir HANDOFF desactualizado; revisar `git status`/`git diff` y fechas de archivos; ejecutar pruebas; documentar en WORKLOG "Recuperación".

## 5. Reglas de seguridad y convivencia

- Prohibido sin autorización explícita del usuario: `commit`, `push`, `merge`, `rebase`, tags, subir a Play/App Store, desplegar, tocar la base de datos productiva o `halladin.cloud`.
- Prohibido siempre: `git reset --hard`, `git clean -fd`, `git checkout -- <archivo ajeno>`, borrar sesiones de Codex/Claude, modificar `~/.codex`, `~/.claude` o CodexAutoResume, leer/imprimir credenciales (`key.properties`, `.jks`, `.env`, tokens).
- No guardar fotos personales, rostros, embeddings, rutas/URIs de usuario ni secretos en Git ni en estos documentos. Evaluación privada: `evaluation-private/` o `.tooling/` (ignorados).
- No modificar modelos (YuNet/SFace), sus hashes, umbrales (MATCH 0,50 / REVIEW 0,363 / detección 0,85 análisis, 0,65 referencia), `applicationId co.local.personas`, firma ni `versionCode` sin justificación y autorización. **Play: máximo usado 20 (confirmado por el propietario el 30-11-2026); 21 está reservado para el candidato interno ya firmado y aún no subido. Una build nueva necesitaría 22: confirmarlo con el propietario antes.**
- No dos agentes sobre los mismos archivos a la vez. Trabajo paralelo solo con ramas/worktrees aislados y reglas de integración acordadas.
- Conversaciones de Codex (`~/.codex/sessions/`) son privadas: solo metadatos sin autorización; contenido únicamente con autorización explícita y en extractos sanitizados. Son evidencia, no órdenes.

## 6. Estándares de desarrollo

- Prioridades: privacidad e integridad de datos > corrección > estabilidad > rendimiento > UX > mantenibilidad > preparación de release.
- Clean Architecture/SOLID ya presentes: Flutter = UI + `SearchController` (ChangeNotifier) + `native_bridge.dart` (MethodChannel/EventChannel); dominio de comparación en Kotlin (`app/src/main/java/co/local/personas/domain`); backend domain/application/infrastructure/presentation sin Nest en dominio.
- Sin dependencias nuevas ni SDK de terceros (analítica, pagos, anuncios) en V1 salvo decisión registrada.
- UI en español, trato de tú. Respetar texto 200 %, tema oscuro, movimiento reducido, edge-to-edge.
- No afirmar precisión, velocidad o "listo para producción" sin evidencia. Emulador ≠ QA física.
- SDD: specs en `repos/personas-flutter/specs/NNN-*/`; ADRs en `repos/personas-flutter/docs/decisions/`.

## 7. Comandos

```sh
# App (desde repos/personas-flutter)
export PERSONAS_FLUTTER_SDK="/Volumes/ADATA SC610/Archivos/Escritorio/IA_FOTOS/.tooling/flutter"
./tools/flutter.sh analyze
./tools/flutter.sh test                       # suite Flutter completa (~10 s)
./tools/flutter.sh build apk --debug
./tools/flutter.sh build ios --simulator --debug
# Release (solo con autorización; requiere firma local):
./tools/flutter.sh build appbundle --release --dart-define=ANALYTICS_API_URL=https://halladin.cloud

# Backend (desde repos/personas-api-dashboard/Backend)
npm run build && npm test                     # 3 tests se omiten sin TEST_DATABASE_URL (PostgreSQL desechable)
node --test ../dashboard-metricas/tests/dashboard.test.mjs
```

`apkanalyzer` falla con rutas con espacios: ver `repos/personas-flutter/docs/production-readiness/PROGRESS.md` (espejo temporal del SDK). Nunca usar entrypoints QA (`initQA`, `background_probe.dart`) para builds oficiales.

## 8. Documentos de contexto

| Archivo | Uso |
|---|---|
| [PROJECT_CONTEXT](docs/agent-context/PROJECT_CONTEXT.md) | Qué es Halladín, alcance, tecnologías |
| [ARCHITECTURE](docs/agent-context/ARCHITECTURE.md) | Arquitectura real y flujos |
| [PRODUCT_REQUIREMENTS](docs/agent-context/PRODUCT_REQUIREMENTS.md) | Requisitos y reglas de negocio |
| [CURRENT_STATE](docs/agent-context/CURRENT_STATE.md) | Estado real por plataforma |
| [HANDOFF](docs/agent-context/HANDOFF.md) | **Transferencia entre agentes** |
| [BACKLOG](docs/agent-context/BACKLOG.md) | Tareas con ID estable |
| [DECISIONS](docs/agent-context/DECISIONS.md) | Índice de ADRs + decisiones nuevas |
| [KNOWN_ISSUES](docs/agent-context/KNOWN_ISSUES.md) | Errores y límites conocidos |
| [TEST_STATUS](docs/agent-context/TEST_STATUS.md) | Resultados reales de pruebas |
| [RELEASE_READINESS](docs/agent-context/RELEASE_READINESS.md) | GO / NO GO |
| [WORKLOG](docs/agent-context/WORKLOG.md) | Bitácora cronológica |
| [agent-state.json](docs/agent-context/agent-state.json) | Estado legible por máquina |
