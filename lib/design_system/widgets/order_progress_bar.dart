import 'package:flutter/material.dart';

import '../radius/app_radius.dart';

/// Figma's progress-bar layers include a light-blue "buffer" segment sized
/// identically to the dark-blue fill segment on top of it — so the buffer
/// is fully occluded and never actually visible. This renders only the
/// visible track + fill, matching what the design actually shows on
/// screen. Colors are local to this widget (not global tokens) since nothing
/// else in the file uses them.
const _trackColor = Color(0xFFD9D9D9);
const _fillColor = Color(0xFF3B82F6);

/// The segmented progress bar shown on the Home screen's active-order card.
class OrderProgressBar extends StatelessWidget {
  const OrderProgressBar({super.key, required this.progress});

  /// Completion fraction, `0.0`–`1.0`.
  final double progress;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadius.circularFull,
      child: LinearProgressIndicator(
        value: progress.clamp(0.0, 1.0),
        minHeight: 10,
        backgroundColor: _trackColor,
        valueColor: const AlwaysStoppedAnimation<Color>(_fillColor),
      ),
    );
  }
}
