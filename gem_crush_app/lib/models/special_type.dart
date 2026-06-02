enum SpecialType {
  rainbow,   // Clears all of one color
  disco,     // Clears entire board (all colors)
  rocketH,   // Clears entire row
  rocketV,   // Clears entire column
  lightning, // Chain lightning — 8 random cells
  meteor,    // 5×5 area explosion
  magicHeart // Converts 8 neighbors to heartRed
}

extension SpecialTypeExt on SpecialType {
  String get label {
    switch (this) {
      case SpecialType.rainbow:   return '🌈';
      case SpecialType.disco:     return '🪩';
      case SpecialType.rocketH:   return '🚀';
      case SpecialType.rocketV:   return '🚀';
      case SpecialType.lightning: return '⚡';
      case SpecialType.meteor:    return '☄️';
      case SpecialType.magicHeart:return '✨';
    }
  }

  String get name2 {
    switch (this) {
      case SpecialType.rainbow:   return 'Rainbow Bomb';
      case SpecialType.disco:     return 'Disco Ball';
      case SpecialType.rocketH:   return 'Rocket →';
      case SpecialType.rocketV:   return 'Rocket ↑';
      case SpecialType.lightning: return 'Lightning';
      case SpecialType.meteor:    return 'Meteor';
      case SpecialType.magicHeart:return 'Magic Heart';
    }
  }
}
