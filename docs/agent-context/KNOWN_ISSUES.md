# Errores y limitaciones conocidos

| ID | Problema | Reproducción | Impacto | Prioridad | Intentos / solución | Estado |
|---|---|---|---|---|---|---|
| KI-001 | Tests no adaptados al diálogo automático de periodo (HAL-011) | `./tools/flutter.sh test` sobre el árbol del 01-12 | 2 fallos en suite | P1 | Claude ajustó `widget_test.dart` y `album_filter_flow_test.dart` (solo tests) el 02-12 | RESUELTO (`4efc590`) |
| KI-002 | Primera búsqueda costosa (≈254 s / 5 000 fotos en emulador) | Escenario A/F en `INFORME_RENDIMIENTO.md` | UX en álbumes grandes | P1 | ADR 011/013; caché solo ayuda en repeticiones | ABIERTO — medir en teléfono físico |
| KI-003 | Frames lentos en emulador bajo carga | Profile 5k | Fluidez no acreditada | P1 | p95 120→85 ms en repetición | ABIERTO — QA física |
| KI-004 | Pérdida de progreso desde el último checkpoint tras muerte del proceso | `am force-stop` durante análisis | Parciales incompletos | P2 | Checkpoint ≤1/s; nunca se presentan como completos | ACEPTADO (documentado) |
| KI-005 | Caché fría tras reiniciar el proceso | Escenario F | Repetir tras reinicio es lento | P2 | Decisión ADR 014; índice cifrado = HAL-040 | ACEPTADO |
| KI-006 | iOS: fotos sin `creationDate` excluidas de rangos de fecha | Filtro de periodo en iOS | Fotos omitidas en filtros | P2 | Álbum completo las incluye | ACEPTADO |
| KI-007 | `apkanalyzer` falla con rutas con espacios del SDK | Verificación de candidato | Herramientas de release | P2 | Espejo temporal del SDK en `/private/tmp` (ver PROGRESS.md) | WORKAROUND |
| KI-008 | Aviso Play edge-to-edge puede seguir apareciendo (llamadas de embedding/plugins) | Subir AAB | Advertencia en Console | P1 | Configuración edge-to-edge explícita; confirmar tras procesar AAB | ABIERTO — HAL-001 |
| KI-009 | Pluralización "1 foto/1 rostro" | Textos con conteo 1 | Cosmético | P2 | — | ABIERTO (HAL-042) |
| KI-010 | ANR de `system_server` en primer arranque del AVD | Emulador nuevo | Ruido en QA de emulador | — | No atribuible a Halladín | ENTORNO |
| KI-011 | Flutter/Gradle avisan de soporte futuro de AGP/Kotlin | Builds Android | Deuda de toolchain | P2 | No actualizado deliberadamente | ABIERTO |
| KI-013 | Con texto 200 % el aviso de periodo vacío/error del diálogo quedaba fuera de la vista | Fuente 2.0, Aplicar periodo sin fotos | El usuario no veía por qué el diálogo seguía abierto | P1 | `Scrollable.ensureVisible` al mostrar el aviso + test de regresión | RESUELTO (`4efc590`) |
| KI-012 | Worktree `/private/tmp/personas-flutter-main` (rama `work/flutter-main-upload`) marcado *prunable* en el monorepo raíz | `git worktree list` | Ninguno funcional | P3 | No tocar sin autorización | INFORMATIVO |
