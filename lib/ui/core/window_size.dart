import 'package:flutter/material.dart';

/// Breakpoint layout mengikuti panduan Material Design 3:
/// - compact  : lebar < 600   (HP portrait)
/// - medium   : 600-839       (HP landscape / tablet kecil)
/// - expanded : >= 840        (tablet)
enum WindowSize { compact, medium, expanded }

/// Mengubah [Size] dari `MediaQuery.sizeOf(context)` menjadi [WindowSize].
WindowSize windowSizeFrom(Size size) {
  if (size.width >= 840) return WindowSize.expanded;
  if (size.width >= 600) return WindowSize.medium;
  return WindowSize.compact;
}

extension WindowSizeX on BuildContext {
  /// Shortcut `context.windowSize` agar pemanggilan di UI lebih ringkas.
  WindowSize get windowSize => windowSizeFrom(MediaQuery.sizeOf(this));
}
