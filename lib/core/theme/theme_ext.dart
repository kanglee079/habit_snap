import 'package:flutter/material.dart';

extension HabitSnapThemeExt on BuildContext {
  ColorScheme get scheme => Theme.of(this).colorScheme;

  Color get textHighEmphasis => scheme.onSurface;

  Color get textMediumEmphasis => scheme.onSurface.withValues(alpha: 0.78);

  Color get textLowEmphasis => scheme.onSurface.withValues(alpha: 0.58);

  Color get outlineSubtle =>
      scheme.outline.withValues(alpha: Brightness.dark == Theme.of(this).brightness ? 0.5 : 0.65);
}
