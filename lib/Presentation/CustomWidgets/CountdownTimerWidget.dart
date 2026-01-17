import 'dart:async';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:flutter/material.dart';

class CountdownTimerWidget extends StatefulWidget {
  final DateTime? expiryTime;
  final VoidCallback onTimerEnd;
  final TextStyle? textStyle;

  const CountdownTimerWidget({
    super.key,
    required this.expiryTime,
    required this.onTimerEnd,
    this.textStyle,
  });

  @override
  State<CountdownTimerWidget> createState() => _CountdownTimerWidgetState();
}

class _CountdownTimerWidgetState extends State<CountdownTimerWidget> {
  Timer? _timer;
  ValueNotifier<Duration>? _remaining;

  @override
  void initState() {
    super.initState();

    if (widget.expiryTime != null) {
      final diff = widget.expiryTime!.difference(DateTime.now());
      _remaining = ValueNotifier<Duration>(
        diff.isNegative ? Duration.zero : diff,
      );
      _startTimer();
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (widget.expiryTime == null) return;

      final diff = widget.expiryTime!.difference(DateTime.now());
      if (diff.isNegative || diff.inSeconds <= 0) {
        _remaining?.value = Duration.zero;
        _timer?.cancel();
        widget.onTimerEnd();
      } else {
        _remaining?.value = diff;
      }
    });
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final h = twoDigits(d.inHours);
    final m = twoDigits(d.inMinutes.remainder(60));
    final s = twoDigits(d.inSeconds.remainder(60));
    return "$h:$m:$s";
  }

  @override
  void dispose() {
    _timer?.cancel();
    _remaining?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.expiryTime == null) {
      return const SizedBox.shrink(); // don't build anything
    }

    return ValueListenableBuilder<Duration>(
      valueListenable: _remaining!,
      builder: (_, remaining, _) {
        return SharedWidgets.textMedium(
          text: _formatDuration(remaining),
          // style: widget.textStyle ??
          //     const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        );
      },
    );
  }
}