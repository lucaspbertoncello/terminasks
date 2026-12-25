import 'package:terminasks/domain/shared/names/name_characters.dart';

/// Where a piece of a name stands: the place of its group and, between two of
/// the same place, its rank: the length of a number, before its digits, or the
/// code of an unknown character.
typedef _Weight = ({double place, int rank, String digits});

final Map<int, int> _placeOf = {
  for (var place = 0; place < nameCharacters.length; place++)
    for (final rune in nameCharacters[place].runes) rune: place,
};

/// The group of the digits.
final double _placeOfNumbers = _placeOfKnown('0');

/// Between the known signs and the currencies.
final double _unknownSign = _placeOfKnown('¤') - 0.5;

/// After every known character.
final double _unknownLetter = nameCharacters.length.toDouble();

/// Characters that read as more than one.
const Map<String, String> _spelledOut = {
  'æ': 'ae',
  'Æ': 'ae',
  'ß': 'ss',
  '™': 'tm',
  '…': '...',
};

/// Accents written apart from their letter, and what only shapes an emoji.
final RegExp _unseen = RegExp(r'[\u0300-\u036f\ufe0e\ufe0f\u200d]');
final RegExp _digit = RegExp('[0-9]');
final RegExp _letter = RegExp(r'\p{L}', unicode: true);
final RegExp _leftZeros = RegExp('^0+');

/// Portuguese order: neither case nor accents count, and a number is read by its
/// value.
int compareNames(String a, String b) {
  final (first, second) = (_weights(a), _weights(b));
  for (var i = 0; i < first.length && i < second.length; i++) {
    final order = _compareWeights(first[i], second[i]);
    if (order != 0) {
      return order;
    }
  }
  return first.length.compareTo(second.length);
}

int _compareWeights(_Weight a, _Weight b) {
  final byPlace = a.place.compareTo(b.place);
  if (byPlace != 0) {
    return byPlace;
  }
  final byRank = a.rank.compareTo(b.rank);
  return byRank != 0 ? byRank : a.digits.compareTo(b.digits);
}

List<_Weight> _weights(String name) {
  final weights = <_Weight>[];
  var number = '';
  for (final rune in name.runes) {
    final character = String.fromCharCode(rune);
    if (_digit.hasMatch(character)) {
      number += character;
      continue;
    }
    if (number.isNotEmpty) {
      weights.add(_numberWeight(number));
      number = '';
    }
    if (_unseen.hasMatch(character)) {
      continue;
    }
    final spelled = _spelledOut[character];
    if (spelled == null) {
      weights.add(_characterWeight(rune, character));
    } else {
      weights.addAll([for (final part in spelled.split('')) _known(part)]);
    }
  }
  return [...weights, if (number.isNotEmpty) _numberWeight(number)];
}

/// Without its zeros at the left, the longer number is the larger one.
_Weight _numberWeight(String number) {
  final value = number.replaceFirst(_leftZeros, '');
  return (place: _placeOfNumbers, rank: value.length, digits: value);
}

_Weight _characterWeight(int rune, String character) {
  if (_placeOf.containsKey(rune)) {
    return _known(character);
  }
  if (_letter.hasMatch(character)) {
    final code = character.toLowerCase().runes.first;
    return (place: _unknownLetter, rank: code, digits: '');
  }
  return (place: _unknownSign, rank: rune, digits: '');
}

_Weight _known(String character) {
  return (place: _placeOfKnown(character), rank: 0, digits: '');
}

double _placeOfKnown(String character) {
  final place = _placeOf[character.runes.first];
  if (place == null) {
    throw StateError('$character is not among the known characters.');
  }
  return place.toDouble();
}
