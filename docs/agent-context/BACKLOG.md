# Backlog priorizado

IDs estables `HAL-NNN`. No existe integración con KanbanFlow accesible (Codex lo registró el 30-11); si se conecta uno externo, conservar sus IDs y anotar aquí la correspondencia en lugar de duplicar.
Estados: PENDING · IN_PROGRESS · BLOCKED · REVIEW · COMPLETED.

| ID | Descripción | Prioridad | Estado | Depende de | Criterios de aceptación | Evidencia | Responsable |
|---|---|---|---|---|---|---|---|
| HAL-001 | Subir AAB 1.0.0+21 a **Pruebas internas** de Play y revisar avisos (firma, permisos, target, 16 KB, edge-to-edge) | P0 | BLOCKED (propietario) | — | AAB procesado sin errores bloqueantes; informe previo al lanzamiento revisado | `docs/production-readiness/CHECKLIST_GOOGLE_PLAY.md` | Propietario |
| HAL-002 | Ejecutar las 14 pruebas físicas y exportar JSON de `FORMULARIO_QA.html` | P0 | BLOCKED (propietario) | HAL-001 | 14 casos registrados; fallos críticos identificados | `PRUEBAS_USUARIO_FINAL.md` | Propietario |
| HAL-003 | Analizar JSON de QA física y abrir tareas por cada fallo | P0 | PENDING | HAL-002 | Cada fallo crítico con ID, reproducción y plan | — | Agente |
| HAL-004 | Completar Seguridad de los datos / permiso de fotos / política en Play Console | P0 | BLOCKED (propietario) | HAL-001 | Declaraciones coherentes con contrato real | `GUIA_PLAY_CONSOLE.md` | Propietario |
| HAL-005 | Aprobación explícita de publicación a producción (versión exacta y países) | P0 | PENDING | HAL-002..004 | Aprobación escrita del propietario | — | Propietario |
| HAL-011 | Diálogo de periodo automático al elegir un álbum (Dropdown + Aplicar/Cancelar, feedback vacío/error visible con texto 200 %) | P1 | COMPLETED | — | Usuario confirmó (02-12); suite verde; verificación visual 100/200 %; commit | `4efc590`; suite 132/1/0; TEST_STATUS | Codex → Claude |
| HAL-012 | Sistema de continuidad multiagente (AGENTS.md, CLAUDE.md, docs/agent-context) | P0 | COMPLETED | — | Archivos creados con datos reales; protocolo documentado | Este directorio | Claude |
| HAL-013 | Versionar el contexto multiagente en el repo activo y dejar accesos en la raíz del workspace | P1 | COMPLETED | — | Protocolo encontrable desde `IA_FOTOS/` y desde `repos/personas-flutter/` | `repos/personas-flutter/AGENTS.md`, `IA_FOTOS/AGENTS.md`, `IA_FOTOS/CLAUDE.md` | Claude |
| HAL-014 | Push de `work/production-readiness-v1` (commits locales de 02-12) | P2 | BLOCKED (autorización) | — | Rama remota actualizada | — | Usuario |
| HAL-015 | Decidir si HAL-011 va en una build 22 antes de producción o tras la QA del AAB 21 | P1 | PENDING | Propietario | Decisión registrada en DECISIONS | — | Propietario |
| HAL-016 | Instalar build de prueba con HAL-011 en el teléfono del propietario | P1 | COMPLETED | — | Actualización sin pérdida de datos; app abre | WORKLOG 02-12 17:50 | Claude |
| HAL-020 | iOS: dispositivo real, acceso limitado, background/bloqueo/llamada, protección de archivos | P1 | PENDING | Firma iOS renovada | Evidencia física por caso | `BACKLOG_IOS.md` | — |
| HAL-021 | iOS: firma Distribution, App Group, Share Extension, archive y App Privacy | P1 | BLOCKED (cuenta Apple del propietario) | HAL-020 | Archive firmado validado | — | Propietario |
| HAL-030 | Infra: backup cifrado + restauración ensayada, monitoreo/salud, scheduler externo de retención | P1 | PENDING | — | Checklist fase 3 de `lanzamiento-startup/07` con evidencia | — | — |
| HAL-031 | Autenticación del dashboard / mantenerlo solo privado | P1 | PENDING | — | Sin exposición pública | `lanzamiento-startup/01` | — |
| HAL-032 | Revisar cambios sin confirmar del backend (dashboard-data, dist, tests, deploy/, public/) y decidir commit | P2 | PENDING | Usuario | Usuario decide conservar/confirmar | `git status` backend | Usuario |
| HAL-040 | Índice facial persistente cifrado / híbrido | P2 | PENDING | Evidencia física (HAL-002) | Solo con ADR nuevo | ADR 014 | — |
| HAL-041 | Paginación de identificadores en consultas de álbum | P2 | PENDING | — | — | `OPTIMIZACION_RECONOCIMIENTO_FACIAL.md` | — |
| HAL-042 | Pluralización "1 foto / 1 rostro" en textos | P2 | PENDING | — | Textos correctos en singular | `BACKLOG_POST_LANZAMIENTO.md` | — |
| HAL-043 | Pausa/reanudación durable y ETA calibrada | P2 | PENDING | — | — | `BACKLOG_POST_LANZAMIENTO.md` | — |
