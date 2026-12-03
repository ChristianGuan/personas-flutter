import 'package:flutter/material.dart' hide SearchController;
import 'app_theme.dart';
import 'native_bridge.dart';
import 'photo_widgets.dart';
import 'search_controller.dart';

/// Answers of [ChildPromptSheet].
enum ChildAnswer { addPhotos, keepGoing, adult }

Color _accent(ColorScheme colors) => colors.brightness == Brightness.dark
    ? HalladinColors.turquoise
    : HalladinColors.tealInk;

/// Shared layout of the reference guidance sheets: badge, title, body and
/// full-width actions stacked by importance, scrollable at 200 % text.
class _GuidanceSheet extends StatelessWidget {
  final IconData icon;
  final String title, body;
  final Widget? visual;
  final List<Widget> children;
  final List<Widget> actions;
  const _GuidanceSheet({
    required this.icon,
    required this.title,
    required this.body,
    this.visual,
    this.children = const [],
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = _accent(colors);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .92,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (visual != null)
                visual!
              else
                Center(
                  child: ExcludeSemantics(
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: .12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(icon, color: accent, size: 34),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Semantics(
                header: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                body,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              if (children.isNotEmpty) ...[
                const SizedBox(height: 16),
                ...children,
              ],
              const SizedBox(height: 24),
              for (var i = 0; i < actions.length; i++) ...[
                if (i > 0) const SizedBox(height: 8),
                actions[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

ButtonStyle _wide = const ButtonStyle(
  minimumSize: WidgetStatePropertyAll(Size.fromHeight(52)),
);

/// Asked once after choosing the main face: age is never inferred.
class ChildPromptSheet extends StatelessWidget {
  const ChildPromptSheet({super.key});

  static Future<ChildAnswer?> show(BuildContext context) =>
      showModalBottomSheet<ChildAnswer>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (_) => const ChildPromptSheet(),
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = _accent(theme.colorScheme);
    Widget tip(IconData icon, String text) => Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          ExcludeSemantics(child: Icon(icon, color: accent)),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
    return _GuidanceSheet(
      icon: Icons.child_care_outlined,
      title: '¿Buscas a un niño o una niña?',
      body:
          'Su cara cambia rápido y se parece a la de otros niños. Con 3 o 4 fotos distintas encontrarás muchas más.',
      children: [
        Text(
          'Elige fotos así:',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        tip(Icons.face_outlined, 'De frente y con buena luz'),
        tip(Icons.wb_sunny_outlined, 'Al aire libre, con gorra o gafas'),
        tip(Icons.event_outlined, 'De fechas cercanas a las que buscas'),
      ],
      actions: [
        FilledButton.icon(
          style: _wide,
          onPressed: () => Navigator.pop(context, ChildAnswer.addPhotos),
          icon: const Icon(Icons.add_photo_alternate_outlined),
          label: const Text('Sí, añadir más fotos'),
        ),
        OutlinedButton(
          style: _wide,
          onPressed: () => Navigator.pop(context, ChildAnswer.keepGoing),
          child: const Text('Sí, seguir con esta foto'),
        ),
        TextButton(
          style: _wide,
          onPressed: () => Navigator.pop(context, ChildAnswer.adult),
          child: const Text('No, es un adulto'),
        ),
      ],
    );
  }
}

/// Shown when the newest reference does not look like the earlier ones.
/// Returns true to keep it.
class OtherPersonSheet extends StatelessWidget {
  final PhotoBridge bridge;
  final Example earlier, newest;
  const OtherPersonSheet({
    super.key,
    required this.bridge,
    required this.earlier,
    required this.newest,
  });

  static Future<bool?> show(BuildContext context, SearchController c) {
    final reference = c.reference, chosen = c.chosen;
    if (reference == null || chosen == null || c.examples.isEmpty) {
      return Future.value(null);
    }
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => OtherPersonSheet(
        bridge: c.bridge,
        earlier: c.examples.last,
        newest: Example(reference, chosen),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    Widget face(Example e, String caption, Color ring) => Flexible(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 104,
            height: 104,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: ring, width: 3),
            ),
            child: ClipOval(
              child: NativePhoto(
                bridge: bridge,
                id: e.reference.image,
                crop: e.face.crop,
                edge: 256,
                label: caption,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            caption,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelLarge,
          ),
        ],
      ),
    );
    return _GuidanceSheet(
      icon: Icons.people_outline,
      visual: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          face(earlier, 'Tu referencia', _accent(colors)),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 40, 12, 0),
            child: ExcludeSemantics(
              child: Icon(Icons.help_outline, color: colors.onSurfaceVariant),
            ),
          ),
          face(newest, 'Foto nueva', HalladinColors.gold),
        ],
      ),
      title: '¿Es la misma persona?',
      body:
          'Estas caras no se parecen lo suficiente. Cada búsqueda encuentra a una sola persona: si mezclas dos, los resultados también se mezclan.',
      children: [
        Text(
          'Con niños o fotos muy distintas puede ser la misma persona.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
      actions: [
        FilledButton(
          style: _wide,
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Sí, es la misma persona'),
        ),
        OutlinedButton(
          style: _wide,
          onPressed: () => Navigator.pop(context, false),
          child: const Text('No, quitar esta foto'),
        ),
      ],
    );
  }
}
