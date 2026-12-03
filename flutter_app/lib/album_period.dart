import 'package:flutter/material.dart' hide SearchController;
import 'app_theme.dart';
import 'photo_widgets.dart';
import 'search_controller.dart';
import 'ui_components.dart';

/// A period the user can analyse. Quick periods are computed from today;
/// custom ones ask for a year, a month or a range first.
class PeriodOption {
  final String key, title, prompt;
  final IconData icon;
  const PeriodOption(this.key, this.title, this.icon, [this.prompt = '']);
}

const quickPeriods = [
  PeriodOption('all', 'Todo el álbum', Icons.photo_library_outlined),
  PeriodOption('7', 'Últimos 7 días', Icons.today_outlined),
  PeriodOption('30', 'Últimos 30 días', Icons.date_range_outlined),
  PeriodOption('3', 'Últimos 3 meses', Icons.calendar_view_month_outlined),
  PeriodOption('6', 'Últimos 6 meses', Icons.event_note_outlined),
  PeriodOption('current', 'Este año', Icons.calendar_today_outlined),
];

const customPeriods = [
  PeriodOption(
    'year',
    'Un año',
    Icons.event_available_outlined,
    'Elige el año',
  ),
  PeriodOption(
    'month',
    'Un mes',
    Icons.calendar_month_outlined,
    'Elige el mes',
  ),
  PeriodOption(
    'custom',
    'Entre fechas',
    Icons.edit_calendar_outlined,
    'Elige inicio y fin',
  ),
];

String photoCount(int n) {
  final digits = n.toString();
  final grouped = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) grouped.write('.');
    grouped.write(digits[i]);
  }
  return n == 1 ? '1 foto' : '$grouped fotos';
}

/// Human label of local [start, end) bounds, showing the inclusive last day.
String periodLabel(BuildContext context, String key, DateTimeRange? bounds) {
  if (bounds == null) return 'Sin filtro de fechas';
  final f = MaterialLocalizations.of(context);
  final start = bounds.start;
  final last = DateTime(bounds.end.year, bounds.end.month, bounds.end.day - 1);
  if (key == 'year' || key == 'current') return '${start.year}';
  if (key == 'month') return f.formatMonthYear(start);
  final year = DateTime.now().year;
  if (start.year == year && last.year == year) {
    return '${f.formatShortMonthDay(start)} – ${f.formatShortMonthDay(last)}';
  }
  return '${f.formatShortDate(start)} – ${f.formatShortDate(last)}';
}

/// Months that hold the album's dated photos, as "enero de 2026" or
/// "diciembre de 2025 a enero de 2026". [span] has an exclusive end month.
String albumSpanLabel(BuildContext context, DateTimeRange span) {
  final f = MaterialLocalizations.of(context);
  final last = DateTime(span.end.year, span.end.month - 1);
  if (last.year == span.start.year && last.month == span.start.month) {
    return f.formatMonthYear(span.start);
  }
  return '${f.formatMonthYear(span.start)} a ${f.formatMonthYear(last)}';
}

/// Summary of the album period on the albums step; opens the period sheet.
class AlbumPeriod extends StatelessWidget {
  final SearchController controller;
  const AlbumPeriod({super.key, required this.controller});

  static Future<void> showPicker(
    BuildContext context,
    SearchController controller,
  ) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => PeriodSheet(controller: controller),
  );

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final filtered = c.fromDate != null && c.untilDate != null;
    final label = filtered
        ? periodLabel(
            context,
            'range',
            DateTimeRange(start: c.fromDate!, end: c.untilDate!),
          )
        : 'Todo el álbum';
    final accent = colors.brightness == Brightness.dark
        ? HalladinColors.turquoise
        : HalladinColors.tealInk;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SelectionSurface(
          selected: false,
          onTap: c.blocked || c.loadingAlbums
              ? null
              : () => showPicker(context, c),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _IconBadge(icon: Icons.date_range_outlined, color: accent),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Periodo a analizar',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        label,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Se analizarán ${photoCount(c.photos.length)} de ${photoCount(c.album!.count)}.',
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Cambiar periodo',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (c.album!.count >= 1000) ...[
          const SizedBox(height: 8),
          const Text(
            'Para encontrar tus recuerdos más rápido, elige un periodo. También puedes analizar el álbum completo.',
          ),
        ],
        if (c.loadingAlbums) ...[
          const SizedBox(height: 8),
          const LinearProgressIndicator(),
        ],
        if (!c.loadingAlbums && c.photos.isEmpty) ...[
          const SizedBox(height: 8),
          const Text(
            'No hay fotos en este periodo. Prueba otro o elige el álbum completo.',
          ),
        ],
        if (c.photos.length >= 1000) ...[
          const SizedBox(height: 8),
          const Text(
            'Esta búsqueda puede tardar y consumir batería. Puedes cancelarla conservando los resultados parciales.',
          ),
        ],
      ],
    );
  }
}

class _IconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _IconBadge({required this.icon, required this.color});
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: color),
    ),
  );
}

/// Bottom sheet with visual period cards, live photo counts per period and a
/// fixed action that states exactly how many photos will be used.
class PeriodSheet extends StatefulWidget {
  final SearchController controller;
  const PeriodSheet({super.key, required this.controller});
  @override
  State<PeriodSheet> createState() => _PeriodSheetState();
}

class _PeriodSheetState extends State<PeriodSheet> {
  late final DateTime _today;
  late final String _albumId;
  late String _selected;
  final Map<String, DateTimeRange?> _bounds = {};
  final Map<String, int?> _counts = {};
  final Set<String> _counting = {};

  /// Months holding the album's dated photos (exclusive end), or null while
  /// unknown or when no photo has a date up to today.
  DateTimeRange? _span;
  bool _applying = false;
  String? _error;

  SearchController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _today = DateTime(now.year, now.month, now.day);
    _albumId = c.album!.id;
    for (final option in quickPeriods) {
      _bounds[option.key] = albumPeriodBounds(option.key, _today);
    }
    _selected = _initialSelection();
    // Counts start after the first frame; until then every card says
    // "Contando…" so nothing looks selectable with an unknown size.
    _counting.addAll(_bounds.keys);
    WidgetsBinding.instance.addPostFrameCallback((_) => _countAll());
  }

  String _initialSelection() {
    if (c.fromDate == null || c.untilDate == null) return 'all';
    for (final option in quickPeriods) {
      final b = _bounds[option.key];
      if (b != null && b.start == c.fromDate && b.end == c.untilDate) {
        return option.key;
      }
    }
    _bounds['custom'] = DateTimeRange(start: c.fromDate!, end: c.untilDate!);
    return 'custom';
  }

  Future<void> _countAll() async {
    for (final key in [..._bounds.keys]) {
      if (!mounted) return;
      await _count(key);
    }
    await _findSpan();
  }

  /// Finds the first and last month with photos through the same count query
  /// as the cards: a binary search over months since 1900, about 22 queries,
  /// without new native calls or reading any photo.
  Future<void> _findSpan() async {
    final first = DateTime(1900);
    final end = DateTime(_today.year, _today.month, _today.day + 1);
    final total = await c.countAlbumPeriod(first, end);
    if (!mounted || total == null || total == 0) return;
    final months =
        (_today.year - first.year) * 12 + _today.month - first.month + 1;
    Future<int?> upTo(int m) => c.countAlbumPeriod(
      first,
      m >= months - 1 ? end : DateTime(first.year, first.month + m + 1),
    );
    Future<int?> lowest(int from, bool Function(int n) ok) async {
      var lo = from, hi = months - 1;
      while (lo < hi) {
        final mid = (lo + hi) ~/ 2;
        final n = await upTo(mid);
        if (!mounted || n == null) return null;
        if (ok(n)) {
          hi = mid;
        } else {
          lo = mid + 1;
        }
      }
      return lo;
    }

    final oldest = await lowest(0, (n) => n > 0);
    if (oldest == null) return;
    final newest = await lowest(oldest, (n) => n >= total);
    if (newest == null || !mounted) return;
    setState(
      () => _span = DateTimeRange(
        start: DateTime(first.year, first.month + oldest),
        end: DateTime(first.year, first.month + newest + 1),
      ),
    );
  }

  /// Last day with photos according to [_span], never after today.
  DateTime? get _spanLastDay {
    final span = _span;
    if (span == null) return null;
    final last = DateTime(span.end.year, span.end.month, 0);
    return last.isAfter(_today) ? _today : last;
  }

  Future<void> _count(String key) async {
    if (!_bounds.containsKey(key)) return;
    final b = _bounds[key];
    setState(() => _counting.add(key));
    final n = await c.countAlbumPeriod(b?.start, b?.end);
    if (!mounted || _bounds[key] != b) return;
    setState(() {
      _counting.remove(key);
      _counts[key] = n;
    });
  }

  Future<void> _pickCustom(String key) async {
    DateTimeRange? bounds;
    if (key == 'custom') {
      final current = _bounds['custom'];
      final span = _span;
      final range = await showDateRangePicker(
        context: context,
        firstDate: DateTime(1900),
        lastDate: _today,
        initialEntryMode: DatePickerEntryMode.calendarOnly,
        initialDateRange: current == null
            ? (span == null
                  ? null
                  : DateTimeRange(start: span.start, end: _spanLastDay!))
            : DateTimeRange(
                start: current.start,
                end: DateTime(
                  current.end.year,
                  current.end.month,
                  current.end.day - 1,
                ),
              ),
        helpText: 'Periodo de búsqueda',
        confirmText: 'Aplicar periodo',
        saveText: 'Aplicar periodo',
        cancelText: 'Cancelar',
      );
      if (range == null) return;
      bounds = albumPeriodBounds('custom', _today, range: range);
    } else {
      final date = await showDatePicker(
        context: context,
        initialDate: _bounds[key]?.start ?? _spanLastDay ?? _today,
        firstDate: DateTime(1900),
        lastDate: _today,
        initialEntryMode: DatePickerEntryMode.calendarOnly,
        initialDatePickerMode: DatePickerMode.year,
        helpText: key == 'year'
            ? 'Elige una fecha del año'
            : 'Elige una fecha del mes',
        confirmText: 'Aplicar periodo',
        cancelText: 'Cancelar',
      );
      if (date == null) return;
      bounds = albumPeriodBounds(key, _today, date: date);
    }
    if (!mounted) return;
    setState(() {
      _bounds[key] = bounds;
      _counts.remove(key);
      _selected = key;
      _error = null;
    });
    await _count(key);
  }

  void _choose(String key) {
    if (_applying) return;
    if (customPeriods.any((o) => o.key == key)) {
      _pickCustom(key);
      return;
    }
    setState(() {
      _selected = key;
      _error = null;
    });
  }

  Future<void> _apply() async {
    final b = _bounds[_selected];
    setState(() {
      _applying = true;
      _error = null;
    });
    await c.filterAlbum(b?.start, b?.end);
    if (!mounted) return;
    if (c.album?.id != _albumId || !c.libraryError) {
      Navigator.pop(context);
      return;
    }
    setState(() {
      _applying = false;
      _error =
          'No pudimos consultar las fotos. Revisa el acceso y vuelve a intentarlo.';
    });
  }

  String? _countText(String key) {
    if (!_bounds.containsKey(key)) return null;
    if (_counting.contains(key)) return 'Contando…';
    final n = _counts[key];
    if (n == null) return 'Sin conteo';
    return n == 0 ? 'Sin fotos' : photoCount(n);
  }

  Widget _card(PeriodOption option, double width) {
    final key = option.key;
    final chosen = _bounds.containsKey(key);
    final subtitle = chosen
        ? periodLabel(context, key, _bounds[key])
        : option.prompt;
    final empty = _counts[key] == 0 && !_counting.contains(key);
    final isCustom = customPeriods.contains(option);
    return SizedBox(
      width: width,
      child: _PeriodCard(
        option: option,
        subtitle: subtitle,
        count: _countText(key),
        selected: _selected == key && chosen,
        empty: empty,
        onTap: _applying || (empty && !isCustom) ? null : () => _choose(key),
      ),
    );
  }

  Widget _grid(List<PeriodOption> options, {bool firstWide = false}) =>
      LayoutBuilder(
        builder: (context, constraints) {
          const gap = 12.0;
          final large = MediaQuery.textScalerOf(context).scale(14) > 18;
          final columns = constraints.maxWidth >= 320 && !large ? 2 : 1;
          final cell = (constraints.maxWidth - gap * (columns - 1)) / columns;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (var i = 0; i < options.length; i++)
                _card(
                  options[i],
                  firstWide && i == 0 ? constraints.maxWidth : cell,
                ),
            ],
          );
        },
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final album = c.album!;
    final count = _counts[_selected];
    final counting = _counting.contains(_selected);
    final ready = _bounds.containsKey(_selected) && !counting && count != 0;
    final action = _applying
        ? 'Aplicando…'
        : counting
        ? 'Contando fotos…'
        : count == null
        ? 'Aplicar periodo'
        : count == 0
        ? 'Este periodo no tiene fotos'
        : 'Usar ${photoCount(count)}';
    Widget section(String title) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: colors.onSurfaceVariant,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .92,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: SizedBox(
                          width: 56,
                          height: 56,
                          child: NativePhoto(
                            bridge: c.bridge,
                            id: album.cover,
                            edge: 160,
                            label: 'Portada de ${album.name}',
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '¿Qué fotos quieres analizar?',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text('${album.name} · ${photoCount(album.count)}'),
                            if (_span != null)
                              Text(
                                'Fotos de ${albumSpanLabel(context, _span!)}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Un periodo más corto se analiza más rápido.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _grid([quickPeriods.first], firstWide: true),
                  section('Recientes'),
                  _grid(quickPeriods.sublist(1, 5)),
                  section('Por calendario'),
                  _grid([quickPeriods.last, ...customPeriods]),
                ],
              ),
            ),
          ),
          Material(
            elevation: 8,
            color: colors.surface,
            child: SafeArea(
              top: false,
              minimum: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_error != null) ...[
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        _error!,
                        style: TextStyle(color: colors.error),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (count == 0 && !counting && _span != null) ...[
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        'Este álbum tiene fotos de ${albumSpanLabel(context, _span!)}.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  FilledButton(
                    onPressed: ready && !_applying ? _apply : null,
                    child: Text(action, textAlign: TextAlign.center),
                  ),
                  TextButton(
                    onPressed: _applying ? null : () => Navigator.pop(context),
                    child: const Text('Cancelar'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodCard extends StatelessWidget {
  final PeriodOption option;
  final String subtitle;
  final String? count;
  final bool selected, empty;
  final VoidCallback? onTap;
  const _PeriodCard({
    required this.option,
    required this.subtitle,
    required this.count,
    required this.selected,
    required this.empty,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = colors.brightness == Brightness.dark
        ? HalladinColors.turquoise
        : HalladinColors.tealInk;
    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      child: Opacity(
        opacity: empty ? .55 : 1,
        child: SelectionSurface(
          selected: selected,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _IconBadge(icon: option.icon, color: accent),
                    const Spacer(),
                    SelectionMark(selected: selected),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  option.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                if (count != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    count!,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: empty ? colors.onSurfaceVariant : accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Local calendar boundaries; the end is exclusive, including the final day.
DateTimeRange? albumPeriodBounds(
  String period,
  DateTime now, {
  DateTime? date,
  DateTimeRange? range,
}) {
  final today = DateTime(now.year, now.month, now.day);
  final tomorrow = DateTime(today.year, today.month, today.day + 1);
  switch (period) {
    case 'all':
      return null;
    case '7':
    case '30':
      return DateTimeRange(
        start: DateTime(
          today.year,
          today.month,
          today.day - int.parse(period) + 1,
        ),
        end: tomorrow,
      );
    case '3':
    case '6':
      final month = DateTime(today.year, today.month - int.parse(period), 1);
      final lastDay = DateTime(month.year, month.month + 1, 0).day;
      return DateTimeRange(
        start: DateTime(month.year, month.month, today.day.clamp(1, lastDay)),
        end: tomorrow,
      );
    case 'current':
      return DateTimeRange(
        start: DateTime(today.year),
        end: DateTime(today.year + 1),
      );
    case 'year':
      return DateTimeRange(
        start: DateTime(date!.year),
        end: DateTime(date.year + 1),
      );
    case 'month':
      return DateTimeRange(
        start: DateTime(date!.year, date.month),
        end: DateTime(date.year, date.month + 1),
      );
    case 'custom':
      return DateTimeRange(
        start: DateTime(range!.start.year, range.start.month, range.start.day),
        end: DateTime(range.end.year, range.end.month, range.end.day + 1),
      );
    default:
      throw ArgumentError.value(period, 'period');
  }
}
