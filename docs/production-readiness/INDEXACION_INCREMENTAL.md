# Indexación incremental

Estado: caché RAM existente, no índice facial persistente nuevo. Android AnalysisCache reserva memoria para embeddings aún no calculados y expulsa LRU. Claves basadas en contenido/pipeline evitan depender únicamente del ID del proveedor. Aliases codificados permiten saltar decode en un hit válido. Nuevas personas reutilizan representaciones existentes durante la sesión. No extrapolar esa capacidad a un álbum de 20000 fotos: el límite de 1024 puede anular hits al recorrerlo de nuevo.

Decisión V1: no escribir embeddings sin cifrar para cumplir el requisito de velocidad. Un índice durable exige diseño, pruebas y validación de licencias/seguridad: SQLite para metadatos y blobs autenticados cifrados con clave en Keychain/Keystore; exclusión de backups; versión de pipeline/modelo; invalidación de contenido y permisos; cuota, poda y borrado verificable. Incorporar por selección explícita, nunca recorrer toda la galería automáticamente. No añadir dependencia hasta revisar compatibilidad y licencia.

Pendiente P0 de aceptación de rendimiento: medir memoria/hits/tiempos en álbumes autorizados; decidir si segmentación más caché de sesión basta para V1. Implementación durable aplazada por riesgo; no declarar esa característica terminada. No enviar fotos ni vectores al backend.
