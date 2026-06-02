import 'gem_type.dart';
import 'special_type.dart';

class BoardCell {
  final GemType gemType;
  final SpecialType? special;

  const BoardCell(this.gemType, [this.special]);

  bool get isSpecial => special != null;

  BoardCell withSpecial(SpecialType s) => BoardCell(gemType, s);

  // Match comparison uses only gemType
  bool sameTypeAs(BoardCell? other) =>
      other != null && gemType == other.gemType;

  @override
  bool operator ==(Object other) =>
      other is BoardCell && gemType == other.gemType && special == other.special;

  @override
  int get hashCode => Object.hash(gemType, special);
}
