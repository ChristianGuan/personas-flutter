@AGENTS.md

# Instrucciones específicas para Claude Code

- Claude sigue exactamente el mismo protocolo de continuidad que Codex (secciones 2–5 de AGENTS.md). No existe un contexto "solo de Claude": todo avance se registra en `docs/agent-context/`.
- Al iniciar: leer `docs/agent-context/HANDOFF.md` y `agent-state.json` antes de cualquier edición; al terminar o ante riesgo de agotar cuota, dejar checkpoint.
- Si la sesión arranca en la raíz `IA_FOTOS/`, su `CLAUDE.md` importa este archivo; las rutas de contexto son relativas a esa raíz.
- La memoria privada de Claude (`~/.claude/...`) no sustituye estos archivos: cualquier hecho que Codex necesite debe quedar en el repositorio.
- Responder al usuario en español.
