# Verificación manual de Play Console — candidato interno

El propietario confirmó el30-11-2026 que el máximo utilizado en todos los canales es20, que el borrador de producción no tiene AAB y autorizó1.0.0+21 con el identificador/firma existentes. No se publicará automáticamente.

| Campo/sección | Qué verificar con la evidencia final |
|---|---|
| Pruebas internas → nueva versión | Cargar exclusivamente el AAB21 verificado, revisar código/nombre, firma y avisos; invitar a probadores autorizados |
| Acceso a fotos/vídeos | Explicar búsqueda local de una persona en álbumes como funcionalidad principal y por qué el selector individual no sustituye álbumes completos; mantener selector como alternativa. La justificación técnica no garantiza aprobación |
| Seguridad de los datos → identificadores | Revisar identificador aleatorio de instalación para analítica; no presentarlo como completamente anónimo |
| Actividad de la app | Revisar interacciones de búsquedas, valoraciones y revisiones agregadas; finalidad analítica, opcionalidad y consentimiento real |
| Diagnóstico/rendimiento | Revisar tiempos, conteos, errores y datos de versión que efectivamente envía el contrato; clasificar conforme al formulario vigente |
| Fotos/vídeos y biometría | Procesamiento local no equivale a recolección fuera del dispositivo. No marcar transmisión si no existe; confirmar comportamiento del binario y proveedores en dispositivo. Los tests de host no certifican todos los SDK |
| Cifrado en tránsito | Endpoint HTTPS obligatorio en release y validación TLS estándar; no confundir el certificado fijado solo del test local con configuración de producción |
| Borrado | Opción de desactivar/borrar métricas y borrar datos locales de sesión, con reintentos offline; describir plazo de retención real del servidor, no inventarlo |
| Compartición | Revisar proveedores/subencargados reales del backend y SDK; compartir fotos por acción expresa del usuario es un flujo distinto del envío de métricas |
| Política de privacidad | URL pública válida, responsable/contacto, procesamiento local, métricas opcionales, retención y borrado coherentes con código y operación real |
| Requisitos técnicos | target36; ELF/ZIP16KB; probar gestos/tres botones y teclado. La desaparición del aviso de Play solo puede comprobarse tras subir el AAB |
| Distribución | Gratuita; Colombia, Argentina, Chile, Ecuador, México y Perú; sin publicidad, facturación ni suscripciones |

No se rellenan declaraciones legales automáticamente ni se certifica cumplimiento universal. El responsable debe contrastar los campos con su operación real, política publicada y binario probado.

Fuentes oficiales revisadas30-11-2026: [Seguridad de datos](https://support.google.com/googleplay/android-developer/answer/10787469), [tipos de datos](https://support.google.com/googleplay/answer/11416267?hl=en), [permisos sensibles](https://support.google.com/googleplay/android-developer/answer/16558241?hl=en), [target SDK](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en), [16KB](https://developer.android.com/guide/practices/page-sizes), [barras en Flutter](https://api.flutter.dev/flutter/services/SystemChrome/setSystemUIOverlayStyle.html).
