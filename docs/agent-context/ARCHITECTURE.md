# Arquitectura real (verificada en código el 2026-12-02)

Rutas relativas a `repos/personas-flutter/` salvo indicación.

## Vista general

```
Flutter UI (lib/main.dart, album_period.dart, ui_components.dart, photo_widgets.dart)
   │  ChangeNotifier
SearchController (lib/search_controller.dart)  ── analytics/ (consent, SQLite outbox, sync, transport HTTPS)
   │  MethodChannel / EventChannel (lib/native_bridge.dart)
   ├── Android: flutter_app/native_android/co/local/personas/flutter/
   │      PhotosBridge.kt  → MediaStore / Photo Picker / fechas (DATE_TAKEN→DATE_ADDED)
   │      AnalysisRuntime.kt → orquesta búsqueda, snapshots, checkpoints, cancelación
   │      AnalysisService.kt → foreground service + notificaciones
   │      └── motor compartido app/src/main/java/co/local/personas/
   │            data/: Photos, BoundedPhotoRead, HeifFallback/Orientation, OpenCvFaces (YuNet+SFace),
   │                   BatchPhotoSearch (productor IO + consumidor nativo serial), AnalysisCache, ContentHash
   │            domain/: Search.kt (comparación coseno, MATCH/REVIEW/NONE), FaceDetections.kt
   └── iOS: flutter_app/ios/Runner/
          PhotosBridge.swift, PhotoStore.swift (PhotoKit), PhotoPreparation.swift (cancelación/plazo 90 s),
          AnalysisSession.swift, BackgroundAnalysis.swift, NativeFaceEngine.mm (OpenCV), ShareExtension/

Analítica (opcional) ──HTTPS──► Backend NestJS (repos/personas-api-dashboard/Backend) ──► PostgreSQL
                                   domain / application / infrastructure (pg, migraciones, retención) / presentation
                                Dashboard privado (dashboard-metricas/, solo loopback/SSH)
```

## Pipeline de reconocimiento (no modificar sin ADR)

Decodificación sRGB ARGB8888, lado máx. 3200, orientación EXIF, fallback HEIC → YuNet en escala completa + 960 con fusión NMS (score ≥0,85 en análisis, ≥0,65 en referencia) → alineación → SFace FP32 sobre recorte y su reflejo (dos vistas, ADR 012) → coseno contra todas las referencias confirmadas → **MATCH ≥0,50**, **REVIEW [0,363; 0,50)**, NONE. Early exit tras una coincidencia en foto grupal.

## Concurrencia y memoria (Android)

- Canal rendezvous: máx. 2 imágenes preparadas, una inferencia nativa a la vez; prepara la siguiente si la actual ≤ min(32 MiB, heap/8) (ADR 011).
- Caché RAM de sesión adaptativa (ADR 014): presupuesto min(32 MiB, heap/6); low-RAM min(8 MiB, heap/16); contabilidad 768 B/foto + 768 B/rostro; LRU con aliases. No persiste embeddings.
- Snapshots privados del último análisis: checkpoint inicial, final y como máximo 1/s con 1 en vuelo (antes cada 25 fotos). Permiten recuperar parciales tras muerte del proceso; no son índice facial.

## Almacenamiento

- Fotos originales: nunca se modifican.
- Snapshot de resultados: caché privada (Android `personas-last-analysis.json`; iOS `PersonasLastAnalysis.json` con protección hasta primer desbloqueo). Android `allowBackup=false`.
- Analítica: SQLite local (schema 3), token en almacenamiento seguro; servidor guarda solo hash del token, retención 30 d y agregados diarios.

## Segmentación por fechas

Consulta de metadatos antes de leer imágenes: Android DATE_TAKEN con fallback DATE_ADDED; iOS `creationDate` (sin fecha → solo en álbum completo). Rangos semiabiertos [inicio, fin) en hora local → epoch ms (`albumPhotos` con `fromMs`/`untilMs`). La UI calcula límites en `albumPeriodBounds` (album_period.dart).

## Backend (contrato)

`POST /v1/analytics/installations`, `POST /v1/analytics/events/batch` (≤50 eventos/64 KiB, ACK parcial), `DELETE /v1/analytics/installations/:id`, `GET /v1/analytics/metrics`, `GET /v1/analytics/history` (admin). Esquemas Zod cerrados, eventos v1/v2, migraciones 001–003 con advisory lock. Detalle: `repos/personas-api-dashboard/Backend/README.md` y `specs/003-optional-analytics/`.

## Monorepo raíz (histórico)

`IA_FOTOS/app` contiene la app Android nativa Compose 0.6.1 y `IA_FOTOS/flutter_app` una copia anterior. No son la fuente activa; la separación se hizo en `2d91909`.
