# Halladín — contexto del proyecto

Actualizado: 2026-12-02 (Claude, reconstruido desde el repositorio).

## Qué es

App móvil (Android e iOS) que encuentra las fotos de una persona dentro de los álbumes del propio teléfono a partir de una foto de referencia. El reconocimiento facial es **local** (YuNet + SFace ONNX vía OpenCV); las fotos y representaciones faciales nunca salen del dispositivo. El usuario revisa, confirma y comparte solo las fotos elegidas mediante el sistema. Los destinatarios no instalan la app.

- Nombre comercial: **Halladín** (antes "Personas"). Identificadores técnicos se conservan: `co.local.personas`, extensión iOS `co.local.personas.share`, repos `personas-flutter` / `personas-api-dashboard`.
- Distribución prevista: gratuita; Colombia, Argentina, Chile, Ecuador, México y Perú. Sin pagos, anuncios ni cuentas en V1.
- Propietario/titular: el usuario (aprobaciones de publicación, Play Console, firma y QA física son suyas).

## Flujo de usuario

Inicio → referencia y elección de rostro (admite referencias complementarias de la misma persona) → álbum local (con filtro opcional por periodo) o selección manual / nube vía Photo Picker / Compartir → análisis local con progreso real, cancelación y continuación en segundo plano → resultados: coincidencias automáticas + "Por revisar" + confirmación/exclusión manual → compartir solo seleccionadas.

## Tecnologías

| Capa | Tecnología |
|---|---|
| App | Flutter 3.47.7 / Dart 3.13 (SDK en `IA_FOTOS/.tooling/flutter`), Android minSdk 28 / target 36, iOS 16+ |
| Motor Android | Kotlin, OpenCV DNN, YuNet (detección) + SFace FP32 (embeddings, dos vistas), módulo `app/` compartido |
| Motor iOS | Swift + Objective-C++ (`NativeFaceEngine.mm`), OpenCV iOS, PhotoKit/PHPicker, mismos ONNX |
| Analítica opcional | SQLite (sqflite) outbox, flutter_secure_storage, workmanager, HttpClient; consentimiento explícito |
| Backend | Node ≥22, TypeScript, NestJS 11, PostgreSQL 17, Zod, Swagger; dashboard Node privado. Dominio `https://halladin.cloud` |

## Alcance V1 / fuera de alcance

Dentro: búsqueda local en álbumes y selecciones, HEIC, nube vía proveedor del sistema, revisión manual, segundo plano y recuperación de parciales, filtros de fecha, caché de sesión adaptativa (Android), analítica opcional.
Fuera: cuentas propias, sincronización automática de nubes, pagos, vídeos, reconocimiento en internet, índice facial persistente (P2, ADR 014), aprendizaje desde resultados.

## Fuentes de verdad detalladas

- Producto: `repos/personas-flutter/docs/product.md`
- Estado de producción: `repos/personas-flutter/docs/production-readiness/` (PROGRESS, INFORME_FINAL_PRODUCCION, PLAN_DE_ACCION)
- Specs SDD: `repos/personas-flutter/specs/001..005`
- Privacidad/analítica: `repos/personas-flutter/docs/analytics-privacy.md`, `analytics-production.md`
- Lanzamiento/infra: `lanzamiento-startup/` (oct-2026)

## Historia resumida

0.1–0.6.1 Android nativo (Compose) → 0.7 migración Flutter → 0.8 segundo plano → 0.9.x analítica v2, primera búsqueda Android, cancelación → 0.9.3+20 última versión subida a Play (según el propietario, máx. 20) → 1.0.0+21 candidato interno firmado el 30-11-2026 (no subido).
Desarrollado con Codex hasta el 01-12-2026; desde el 02-12-2026 alternan Codex y Claude Code con este protocolo.
