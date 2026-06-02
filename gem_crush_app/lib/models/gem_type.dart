import 'package:flutter/material.dart';

enum GemType { heart, lollipop, chocoBall, gem }

extension GemTypeExt on GemType {
  Color get primaryColor {
    switch (this) {
      case GemType.heart:    return const Color(0xFFDD0022);
      case GemType.lollipop: return const Color(0xFFFF2D78);
      case GemType.chocoBall:return const Color(0xFF6B3000);
      case GemType.gem:      return const Color(0xFF00CCFF);
    }
  }

  String get displayName {
    switch (this) {
      case GemType.heart:    return 'Heart';
      case GemType.lollipop: return 'Lollipop';
      case GemType.chocoBall:return 'Choco';
      case GemType.gem:      return 'Gem';
    }
  }

  String get emoji {
    switch (this) {
      case GemType.heart:    return '❤️';
      case GemType.lollipop: return '🍭';
      case GemType.chocoBall:return '🍫';
      case GemType.gem:      return '💎';
    }
  }
}
