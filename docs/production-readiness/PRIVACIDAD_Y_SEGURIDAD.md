# Privacidad y seguridad

Inspección: fotos/rostros viajan por el puente nativo local; transporte de métricas JSON separado con esquemas cerrados, HTTPS obligatorio en release, sin redirects y timeout 10 s. Pruebas de contrato rechazan propiedades privadas. No es captura de tráfico del release ni auditoría exhaustiva de dependencias. Android deshabilita backups y tiene reglas de extracción; caché facial en memoria. iOS guarda contexto/resultados en Caches. Se añade completeFileProtectionUntilFirstUserAuthentication a las escrituras atómicas del snapshot: protección del sistema hasta el primer desbloqueo tras reiniciar, compatible con background posterior. No equivale a un índice biométrico cifrado nuevo. Verificar físicamente protección, bloqueo y revocaciones antes de aprobar.

Métricas opcionales: identificador de instalación, eventos de uso, tiempos y conteos. No describirlas como anónimas de forma absoluta. Revisión manual requerida de la política publicada y Seguridad de los datos: declarar diagnósticos/interacciones/identificadores según contrato y comportamiento final, finalidad analítica, opcionalidad, cifrado en tránsito, borrado y retención; distinguir tratamiento local de biometría de datos efectivamente enviados. No marcar fotos/embeddings como recolectados si nunca salen del dispositivo; confirmar con captura de red del release. No completar respuestas legales automáticamente.

Acceso amplio: la búsqueda en álbumes es un posible motivo funcional, no una aprobación garantizada. Explicar por qué Photo Picker no cubre álbumes completos; conservar selector individual como alternativa. Acceso limitado debe limitar búsqueda al subconjunto autorizado.

Fuentes oficiales consultadas 2026-11-30:
- [Google Play, permisos sensibles](https://support.google.com/googleplay/android-developer/answer/16558241?hl=en)
- [Apple, biblioteca limitada](https://developer.apple.com/documentation/photokit/delivering-an-enhanced-privacy-experience-in-your-photos-app)
- [Apple App Review](https://developer.apple.com/app-store/review/guidelines/)

No se declara cumplimiento legal verificado. Pendientes: red release, secretos en artefacto, SBOM/licencias, protección de resultados iOS y pruebas de revocación/almacenamiento lleno.
