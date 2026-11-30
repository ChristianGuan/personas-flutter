import 'dart:async';
import 'package:flutter/material.dart' hide SearchController;
import 'search_controller.dart';

class ProcessingTime extends StatefulWidget {
  final SearchController controller;
  const ProcessingTime({super.key, required this.controller});
  @override
  State<ProcessingTime> createState() => _ProcessingTimeState();
}

class _ProcessingTimeState extends State<ProcessingTime> {
  Timer? _timer;
  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && widget.controller.analysing) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final elapsed = widget.controller.processingElapsed;
    if (elapsed == null)
      return const Text(
        'Búsqueda recuperada. El tiempo anterior no está disponible.',
      );
    final minutes = elapsed.inMinutes;
    final seconds = (elapsed.inSeconds % 60).toString().padLeft(2, '0');
    return Text('Tiempo transcurrido: $minutes:$seconds');
  }
}
