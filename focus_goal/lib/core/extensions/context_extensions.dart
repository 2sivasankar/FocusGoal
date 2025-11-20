//context_extension.dart
import 'package:flutter/material.dart';

extension ContextExtensions on BuildContext {
  TextTheme get text => Theme.of(this).textTheme;
  ColorScheme get colors => Theme.of(this).colorScheme;
}
