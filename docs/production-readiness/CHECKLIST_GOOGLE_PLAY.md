# Checklist Google Play —1.0.0+21

- [x] Propietario confirmó máximo utilizado20 y autorizó21; borrador producción sin AAB.
- [x] Pubspec1.0.0+21, applicationId co.local.personas, certificado original, target36, mismas ABI.
- [x] Línea base y72escenarios medidos, caché adaptativa acotada, regresión de decisiones/precisión sin cambiar umbrales/modelos.
- [x] Candidato AAB firmado, bundletool validate, firma, ELF64/ZIP16KB, tamaño y SHA; evidencia candidate-verification.json.
- [x] Actualización aislada desde APK20 firmado sin desinstalar; se preservan consentimiento/preferencias/identidad/cola. Ver cadena exacta en android-upgrade-20-to-21.json.
- [ ] Propietario: revisar Seguridad de los datos, fotos/vídeos, política y mantenimiento productivo con GUIA_PLAY_CONSOLE.
- [ ] Confirmar gratuita y países: Colombia, Argentina, Chile, Ecuador, México y Perú.
- [ ] Cargar manualmente AAB a pruebas internas; no asociarlo aún al borrador de producción.
- [ ] Revisar advertencias del AAB procesado e informe previo al lanzamiento, incluida edge-to-edge y permisos de fotos.
- [ ] Instalar actualización desde Play Internal Testing en teléfono que tenga versión anterior de Play. No desinstalar para resolver problemas de firma.
- [ ] Ejecutar14pruebas de PRUEBAS_USUARIO_FINAL y devolverJSON del FORMULARIO_QA con evidencias autorizadas.
- [ ] Resolver fallos críticos y aprobar manualmente publicación. Este candidato NO ESTÁ APROBADO PARA PRODUCCIÓN.

Artefacto: `.tooling/release-21/halladin-1.0.0-21-internal.aab`. No usar APK/debug/profile ni el paquete QA. Play App Signing puede usar un certificado de distribución distinto de la clave de subida verificada localmente. No se subió ni publicó nada.

Fuentes oficiales consultadas2026-11-30: [target SDK](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en), [16KB](https://developer.android.com/guide/practices/page-sizes), [Android16 edge-to-edge](https://developer.android.com/about/versions/16/behavior-changes-16), [Flutter edge-to-edge](https://docs.flutter.dev/release/breaking-changes/default-systemuimode-edge-to-edge). No usar opt-out para ocultar problemas de márgenes; la Console debe reprocesar el artefacto para confirmar sus advertencias.
