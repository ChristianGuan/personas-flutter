import 'package:flutter/material.dart' hide SearchController;
import 'search_controller.dart';

/// Dates are local calendar dates; the native queries use [start, end).
class AlbumPeriod extends StatelessWidget {
  final SearchController controller;
  const AlbumPeriod({super.key, required this.controller});

  static Future<void> showPicker(
    BuildContext context,
    SearchController controller,
  ) async {
    const options = {
      'all': 'Álbum completo',
      '7': 'Últimos 7 días',
      '30': 'Últimos 30 días',
      '3': 'Últimos 3 meses',
      '6': 'Últimos 6 meses',
      'current': 'Año actual',
      'year': 'Seleccionar año',
      'month': 'Seleccionar mes',
      'custom': 'Rango personalizado',
    };
    String? selected = controller.fromDate == null ? 'all' : null;
    var applying = false;
    String? feedback;
    // With large text the feedback can fall below the visible part of the
    // dialog; it is scrolled into view so the user sees why it stayed open.
    final feedbackKey = GlobalKey();
    void revealFeedback() =>
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final target = feedbackKey.currentContext;
          if (target != null && target.mounted) {
            Scrollable.ensureVisible(
              target,
              alignment: 0,
              duration: const Duration(milliseconds: 200),
            );
          }
        });
    final albumId = controller.album!.id;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          scrollable: true,
          title: const Text('¿Qué fotos quieres analizar?'),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(controller.album!.name),
                  const SizedBox(height: 8),
                  const Text('Elige un periodo o analiza el álbum completo.'),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    key: ValueKey(selected),
                    initialValue: selected,
                    itemHeight: null,
                    isDense: false,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Periodo de búsqueda',
                      border: OutlineInputBorder(),
                    ),
                    hint: const Text('Selecciona un periodo'),
                    items: [
                      for (final option in options.entries)
                        DropdownMenuItem(
                          value: option.key,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(option.value),
                          ),
                        ),
                    ],
                    onChanged: applying
                        ? null
                        : (value) => setState(() {
                            selected = value;
                            feedback = null;
                          }),
                  ),
                  if (applying) ...[
                    const SizedBox(height: 16),
                    const Text('Consultando fotos del periodo…'),
                  ],
                  if (feedback != null) ...[
                    const SizedBox(height: 16),
                    Column(
                      key: feedbackKey,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(liveRegion: true, child: Text(feedback!)),
                        if (!controller.libraryError)
                          TextButton(
                            onPressed: applying
                                ? null
                                : () => setState(() {
                                    selected = 'all';
                                    feedback = null;
                                  }),
                            child: const Text('Elegir álbum completo'),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: applying ? null : () => Navigator.pop(dialogContext),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: selected == null || applying
                  ? null
                  : () async {
                      setState(() {
                        applying = true;
                        feedback = null;
                      });
                      final applied = await AlbumPeriod(
                        controller: controller,
                      )._choose(dialogContext, selected!);
                      if (!dialogContext.mounted) return;
                      if (controller.album?.id != albumId) {
                        Navigator.pop(dialogContext);
                        return;
                      }
                      if (applied &&
                          !controller.libraryError &&
                          controller.photos.isNotEmpty) {
                        Navigator.pop(dialogContext);
                        return;
                      }
                      setState(() {
                        applying = false;
                        if (applied) {
                          feedback = controller.libraryError
                              ? 'No pudimos consultar las fotos. Revisa el acceso y vuelve a intentarlo.'
                              : 'No hay fotos en este periodo. Elige otro periodo o el álbum completo para poder buscar.';
                        }
                      });
                      if (feedback != null) revealFeedback();
                    },
              child: const Text('Aplicar'),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> _choose(BuildContext context, String period) async {
    DateTime? date;
    DateTimeRange? range;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (period == 'year' || period == 'month') {
      date = await showDatePicker(
        context: context,
        initialDate: controller.fromDate ?? today,
        firstDate: DateTime(1900),
        lastDate: today,
        initialDatePickerMode: DatePickerMode.year,
        helpText: period == 'year'
            ? 'Elige una fecha del año'
            : 'Elige una fecha del mes',
        confirmText: 'Aplicar periodo',
        cancelText: 'Cancelar',
      );
      if (date == null) return false;
    } else if (period == 'custom') {
      range = await showDateRangePicker(
        context: context,
        firstDate: DateTime(1900),
        lastDate: today,
        helpText: 'Periodo de búsqueda',
        confirmText: 'Aplicar periodo',
        saveText: 'Aplicar periodo',
        cancelText: 'Cancelar',
      );
      if (range == null) return false;
    }
    final bounds = albumPeriodBounds(period, today, date: date, range: range);
    await controller.filterAlbum(bounds?.start, bounds?.end);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final format = MaterialLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'El álbum contiene ${c.album!.count} fotos. Se analizarán ${c.photos.length}.',
        ),
        if (c.album!.count >= 1000)
          const Text(
            'Para encontrar tus recuerdos más rápido, elige un periodo. También puedes analizar el álbum completo.',
          ),
        if (c.fromDate != null && c.untilDate != null)
          Text(
            '${format.formatShortDate(c.fromDate!)} – ${format.formatShortDate(c.untilDate!.subtract(const Duration(microseconds: 1)))}',
          ),
        TextButton.icon(
          onPressed: c.blocked || c.loadingAlbums
              ? null
              : () => showPicker(context, c),
          icon: const Icon(Icons.date_range_outlined),
          label: const Text('Elegir periodo ▾'),
        ),
        if (c.loadingAlbums) const LinearProgressIndicator(),
        if (!c.loadingAlbums && c.photos.isEmpty)
          const Text(
            'No hay fotos en este periodo. Prueba otro o elige el álbum completo.',
          ),
        if (c.photos.length >= 1000)
          const Text(
            'Esta búsqueda puede tardar y consumir batería. Puedes cancelarla conservando los resultados parciales.',
          ),
      ],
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
