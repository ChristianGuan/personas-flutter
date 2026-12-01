# Plan vigente — Fase2

| Prioridad | Trabajo | Estado/criterio |
|---|---|---|
| P0 técnico | Benchmark real100–20k y caché | Cerrado:72escenarios,36pares iguales,0errores, presupuesto acotado; ADR014 |
| P0 técnico | Precisión sin cambiar modelo/umbral | Regresión controlada400originales aprobada; grupos/edades/oclusiones reales requieren propietario |
| P0 técnico | Cancelación, archivos malos, proceso y almacenamiento | Cerrado automatizable: pipeline crítico, recuperación real,5tests runtime con error AtomicFile visible |
| P0 técnico | Privacidad/métricas offline | TLS real del servicio aprobado; artefacto revisado, política publicada consistente; tráfico release/hardware y Console externos |
| P0 técnico | Upgrade y AAB21 | Firmado verificado; cadena de actualización aislada preserva datos; Internal Testing físico pendiente |
| P1 | UI Android15/16 y accesibilidad | Matriz/evidencia edge-to-edge-qa; completar14pruebas físicas antes de producción |
| P0 externo | QA y aprobación final Google Play | Propietario carga interno, revisa Console, prueba teléfono/álbumes autorizados y aprueba publicación |
| iOS independiente | App Store | NO GO: falta dispositivo/limited/background/archive/firma/declaraciones; no bloquea Android |
| P2 | Índice facial cifrado/híbrido | Aplazado por ADR014, solo si evidencia física lo hace necesario |
| P2 | Monetización | Sin SDK ni implementación en V1 |

No repetir auditoría,72benchmarks ni pruebas backend sin cambios. No ampliar alcance por deuda no bloqueante. No publicar ni subir automáticamente. Instrucciones exactas, estado y commits en PROGRESS.md.
