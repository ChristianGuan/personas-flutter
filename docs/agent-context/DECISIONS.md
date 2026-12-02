# Registro de decisiones

Los ADR completos viven en `repos/personas-flutter/docs/decisions/` (fuente de verdad). Aquí: índice + decisiones nuevas que aún no tienen ADR.

## Índice de ADRs vigentes

| ADR | Decisión | Consecuencia clave |
|---|---|---|
| 001 | YuNet + SFace (ONNX, OpenCV), contrato FaceRecognizerSF | No cambiar preprocesamiento ni modelos; hashes fijados en `tools/models.py` |
| 002 | Stack (Kotlin/Compose inicial) | Sustituido en UI por 009 |
| 003 | Flujo visual en pasos y álbumes reales con permiso opcional | Selección manual siempre disponible |
| 004 | Referencias complementarias confirmadas | Solo en sesión; sin aprendizaje |
| 005 | Nube vía Photo Picker / Compartir / Archivos | Sin OAuth ni cuentas propias |
| 006 | Rendimiento sin reducir reconocimiento | Early exit, caché RAM, prefetch acotado |
| 007 | Filtro estricto MATCH 0,50 + "Por revisar" ≥0,363 | Calibrado con 20 sujetos públicos, evaluado con otros 20 |
| 008 | HEIC con fallback local, sRGB 8 bits | Límite 64 MiB / 100 MP, ARM |
| 009 | Migración a Flutter (UI/sesión compartida, motores nativos) | — |
| 010 | Análisis en segundo plano y recuperación | Foreground service Android; iOS 26+ continuación |
| 011 | Solapar preparación e inferencia Android, umbral min(32 MiB, heap/8) | −24 % en muestra emparejada |
| 012 | Descriptor de dos vistas (original + espejo) | Umbrales sin cambios; doble inferencia SFace en frío |
| 013 | Optimizar lectura; conservar OpenCV (ORT/NNAPI descartados por medición) | — |
| 014 | Caché de sesión adaptativa V1 en vez de índice persistente | Reinicio = caché fría (deliberado); índice cifrado P2 |

## Decisiones de proceso y producto (sin ADR)

| Fecha | Decisión | Justificación | Alternativas | Consecuencias |
|---|---|---|---|---|
| 2026-10-27 | Separar repos móvil (`personas-flutter`) y API/dashboard (`personas-api-dashboard`); monorepo raíz queda histórico | Despliegue y permisos independientes | Monorepo | Trabajar solo en `repos/*`; no incorporar cambios del raíz |
| 2026-10-27 | Marca visible **Halladín**, conservar `co.local.personas` | Mantener actualizaciones y firma | Nuevo applicationId | Capturas/textos con nueva marca |
| 2026-10-28 | Contador del paso 3 no es bug (revisado por el usuario) | Confirmación del usuario | — | Cerrado |
| 2026-11-30 | Propietario: máx. Play 20; autoriza 1.0.0+21 con clave existente | Confirmación en Play Console | — | Próxima build nueva = 22 (confirmar) |
| 2026-11-30 | Android puede lanzarse antes que iOS; dictámenes independientes | Riesgos y pendientes distintos | Lanzamiento simultáneo | BACKLOG iOS separado |
| 2026-11-30 | Sin pagos/anuncios/SDK nuevos en V1 | Validar producto primero | — | Monetización P2 |
| 2026-12-02 | Contexto multiagente versionado en `repos/personas-flutter` (AGENTS.md, CLAUDE.md, docs/agent-context); accesos sin versionar en la raíz `IA_FOTOS/` | Versionado en el repo activo + encontrable desde el directorio que abren los agentes | Solo en la raíz (sin versionar); copia en cada repo | El backend se documenta desde el repo móvil; rutas relativas a la raíz del workspace |
| 2026-12-02 | Usuario confirma: al elegir un álbum se abre automáticamente el diálogo de periodo (HAL-011) | Confirmación explícita del usuario | Menú emergente opcional previo | El AAB 21 no lo incluye |
