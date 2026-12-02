# Estado de pruebas (solo resultados con evidencia)

Entorno host: macOS ARM64, Flutter 3.47.7 (`IA_FOTOS/.tooling/flutter`), Dart 3.13. Evidencia detallada de fase 2: `repos/personas-flutter/docs/production-readiness/evidence/`.

## Última ejecución (Claude, 2026-12-02)

| Suite | Comando (desde `repos/personas-flutter`) | Árbol | Resultado |
|---|---|---|---|
| Flutter analyze | `./tools/flutter.sh analyze` | HEAD `2be6794` + cambios HAL-011 | **Sin incidencias** |
| Flutter tests (1ª) | `./tools/flutter.sh test` | HEAD + cambios de Codex del 01-12 sin modificar | 129 ✔ / 1 omitida / **2 ✘** (KI-001) |
| Flutter tests (2ª) | `./tools/flutter.sh test` | + ajustes de tests de Claude | 131 ✔ / 1 omitida / 0 ✘ |
| Regresión texto 200 % | `test album_filter_flow_test.dart --plain-name "large text scrolls"` | sin / con corrección | ✘ sin corrección (esperado) / ✔ con corrección |
| Flutter analyze + tests (3ª) | `analyze` + `test` | commit `4efc590` | **Sin incidencias; 132 ✔ / 1 omitida / 0 ✘** |
| Visual HAL-011 (emulador) | APK profile QA (`tools/android_ui_qa`, `co.local.personas.qa.ui`), AVD `Halladin_Phase2_API36` 720×1280 | commit `4efc590` | Diálogo, desplegable, error y Cancelar correctos a fuente 1.0 y 2.0; aviso visible a 2.0 tras la corrección. Capturas solo locales (scratchpad de la sesión, contienen una cara pública AT&T) |

Logs locales (fuera de Git, pueden borrarse): scratchpad de la sesión de Claude (`analyze*.txt`, `test*.txt`).

| Instalación en teléfono CPH2637 | `adb install -r` release local `55be2547…` | `78896a3` | Actualización OK, datos conservados (firstInstallTime intacto), arranque sin crashes. No es QA funcional |

## Resultados heredados (Codex, fase 2, 30-11-2026) — no repetidos

| Tipo | Resultado | Evidencia |
|---|---|---|
| Flutter | 102 ✔ / 1 omitida (antes de HAL-011) | `evidence/flutter-tests.txt` |
| JVM (Kotlin) | 39 ✔ | `evidence/jvm-tests.json` |
| Android runtime instrumentado | 5 ✔ (cancelación/Main/AtomicFile/nueva ejecución) | `phase2/android-runtime-completion-final.txt` |
| Android fechas (MediaStore real) | 2 ✔ | `phase2/android-date-and-missing-metadata.txt` |
| Pipeline / rendimiento | 72 escenarios, 36 pares idénticos, 0 errores | `phase2/pipeline-*.json`, `INFORME_RENDIMIENTO.md` |
| Precisión (AT&T 400, no ciega) | 1 ref 179TP/1FN/0FP; 2 refs 160/0/0; 4 refs 120/0/0 | `phase2/native-accuracy.json` |
| Muerte de proceso | 400/5000 parciales recuperados | `phase2/android-process-death.json` |
| Upgrade firmado 20→21 | Datos preservados | `phase2/android-upgrade-20-to-21.json` |
| Release en emulador API 36 / 16 KB | Photo Picker, limitado 1/3, búsqueda 1/1, offline, revocación OS | `phase2/release-runtime-16kb.json`, `android-os-revocation.json`, `edge-to-edge-qa.json` |
| Seguridad/privacidad TLS (host) | Consentimiento y contrato respetados | `phase2/https-privacy-host.json` |
| iOS | Build simulador 1.0.0+21 ✔; PhotoKit full/denied ✔ (simulador) | `phase2/ios-final-build.txt`, `photokit-*.json` |
| Backend | 5 ✔ con PostgreSQL 17 desechable; dashboard 6 ✔ | `evidence/backend-validation.json` |
| Candidato AAB | Firma, bundletool, 14 ELF64/ZIP 16 KB, HTTPS, sin fixtures QA | `phase2/candidate-verification.json` |

## Sin evidencia (NO aprobado)

- QA física en teléfono (14 casos del propietario), rendimiento/temperatura/batería reales.
- Precisión con álbumes familiares reales (grupos, edades, oclusiones).
- iOS en dispositivo, firma Distribution, archive.
- Captura de tráfico de red del APK release en hardware.
- Carga sostenida del backend, backup/restore productivo.
- HAL-011 en teléfono físico y con un álbum MediaStore real (el emulador usó un álbum sintético que produce error de consulta).
