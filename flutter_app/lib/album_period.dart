import 'package:flutter/material.dart' hide SearchController;
import 'search_controller.dart';

/// Dates are local calendar dates; the native queries use [start, end).
class AlbumPeriod extends StatelessWidget {
  final SearchController controller;
  const AlbumPeriod({super.key, required this.controller});

  Future<void> _choose(BuildContext context, String period) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    DateTime? start, end;
    switch (period) {
      case '7':
      case '30':
        start = DateTime(
          today.year,
          today.month,
          today.day - int.parse(period) + 1,
        );
        end = DateTime(today.year, today.month, today.day + 1);
      case '3':
      case '6':
        final month = DateTime(today.year, today.month - int.parse(period), 1);
        final lastDay = DateTime(month.year, month.month + 1, 0).day;
        start = DateTime(month.year, month.month, today.day.clamp(1, lastDay));
        end = DateTime(today.year, today.month, today.day + 1);
      case 'current':
        start = DateTime(today.year);
        end = DateTime(today.year + 1);
      case 'year':
      case 'month':
        final date = await showDatePicker(
          context: context,
          initialDate: today,
          firstDate: DateTime(1900),
          lastDate: today,
          initialDatePickerMode: DatePickerMode.year,
          helpText: period == 'year'
              ? 'Elige una fecha del año'
              : 'Elige una fecha del mes',
        );
        if (date == null) return;
        start = period == 'year'
            ? DateTime(date.year)
            : DateTime(date.year, date.month);
        end = period == 'year'
            ? DateTime(date.year + 1)
            : DateTime(date.year, date.month + 1);
      case 'custom':
        final range = await showDateRangePicker(
          context: context,
          firstDate: DateTime(1900),
          lastDate: today,
          helpText: 'Periodo de búsqueda',
        );
        if (range == null) return;
        start = range.start;
        end = DateTime(range.end.year, range.end.month, range.end.day + 1);
      case 'all':
        break;
    }
    await controller.filterAlbum(start, end);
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
        PopupMenuButton<String>(
          enabled: !c.blocked && !c.loadingAlbums,
          onSelected: (value) => _choose(context, value),
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'all', child: Text('Álbum completo')),
            PopupMenuItem(value: '7', child: Text('Últimos 7 días')),
            PopupMenuItem(value: '30', child: Text('Últimos 30 días')),
            PopupMenuItem(value: '3', child: Text('Últimos 3 meses')),
            PopupMenuItem(value: '6', child: Text('Últimos 6 meses')),
            PopupMenuItem(value: 'current', child: Text('Año actual')),
            PopupMenuItem(value: 'year', child: Text('Seleccionar año')),
            PopupMenuItem(value: 'month', child: Text('Seleccionar mes')),
            PopupMenuItem(value: 'custom', child: Text('Rango personalizado')),
          ],
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('Elegir periodo ▾'),
          ),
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
