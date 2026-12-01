# Privacidad y seguridad — cierre fase2

Fotos y representaciones faciales permanecen en el motor local. No se añadió persistencia de embeddings. La caché es RAM acotada; los snapshots privados conservan identificadores/resultados necesarios para recuperar sesión. Android deshabilita backups; iOS protege escrituras hasta primer desbloqueo tras reiniciar.

Prueba TLS real en host: servicio/controlador/SQLite/transporte HTTPS, con certificado efímero y pinning exclusivo de loopback en el test. Sin solicitudes antes del consentimiento; esquema permitido sin fotos/rutas/embeddings ni sentinels privados; borrado autenticado y no nuevos eventos tras revocación. No debilita la confianza TLS del APK y no es captura de tráfico del release. Evidence phase2/https-privacy-host.json. Selección y reconocimiento locales ejecutados sin conectividad en el paquete QA.

Política pública https://halladin.cloud/privacidad respondió200 y su texto revisado coincide con contrato: tratamiento local, analítica opcional, eliminación diferida sin conexión, eventos individuales máximo30d mediante mantenimiento. SHA del contenido en public-privacy-review.json. La ejecución efectiva del mantenimiento productivo y las declaraciones de Play requieren verificación externa del propietario; no se certifica cumplimiento legal por revisar texto.

Artefacto release21: endpoint HTTPS halladin.cloud; certificado original; no debug/backup; fixtures/entry point QA ausentes; patrones conocidos de claves privadas/AWS no encontrados. La búsqueda heurística no garantiza ausencia de cualquier secreto. tools/verify_internal_candidate.py y candidate-verification.json documentan alcance. No se incluyen tokens/SQLite privados ni rostros en Git.

La prueba de actualización con red apagada preservó consentimiento/identificador/preferencias protegidas/eventos pendientes. La revocación real del OS en API36 produjo3errores visibles sin resultados cacheados. El release final también respetó acceso limitado real1de3con READ_MEDIA_IMAGES denegado. Se mantienen pruebas de permisos/tráfico en hardware separadas de excepciones inyectadas. Ver QA y formulario físico. No se accedió al teléfono ni a fotos privadas.

## Registro de fase1 (sus pendientes se sustituyen por los estados anteriores)

# Privacidad y seguridad

Inspección: fotos/rostros viajan por el puente nativo local; transporte de métricas JSON separado con esquemas cerrados, HTTPS obligatorio en release, sin redirects y timeout 10 s. Pruebas de contrato rechazan propiedades privadas. No es captura de tráfico del release ni auditoría exhaustiva de dependencias. Android deshabilita backups y tiene reglas de extracción; caché facial en memoria. iOS guarda contexto/resultados en Caches. Se añade completeFileProtectionUntilFirstUserAuthentication a las escrituras atómicas del snapshot: protección del sistema hasta el primer desbloqueo tras reiniciar, compatible con background posterior. No equivale a un índice biométrico cifrado nuevo. Verificar físicamente protección, bloqueo y revocaciones antes de aprobar.

Métricas opcionales: identificador de instalación, eventos de uso, tiempos y conteos. No describirlas como anónimas de forma absoluta. Revisión manual requerida de la política publicada y Seguridad de los datos: declarar diagnósticos/interacciones/identificadores según contrato y comportamiento final, finalidad analítica, opcionalidad, cifrado en tránsito, borrado y retención; distinguir tratamiento local de biometría de datos efectivamente enviados. No marcar fotos/embeddings como recolectados si nunca salen del dispositivo; confirmar con captura de red del release. No completar respuestas legales automáticamente.

Acceso amplio: la búsqueda en álbumes es un posible motivo funcional, no una aprobación garantizada. Explicar por qué Photo Picker no cubre álbumes completos; conservar selector individual como alternativa. Acceso limitado debe limitar búsqueda al subconjunto autorizado.

Fuentes oficiales consultadas 2026-11-30:
- [Google Play, permisos sensibles](https://support.google.com/googleplay/android-developer/answer/16558241?hl=en)
- [Apple, biblioteca limitada](https://developer.apple.com/documentation/photokit/delivering-an-enhanced-privacy-experience-in-your-photos-app)
- [Apple App Review](https://developer.apple.com/app-store/review/guidelines/)

No se declara cumplimiento legal verificado. Pendientes: red release, secretos en artefacto, SBOM/licencias, protección de resultados iOS y pruebas de revocación/almacenamiento lleno.
