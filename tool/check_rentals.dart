import '../lib/models/equipment_listing.dart';

void main() {
  const valid = {
    'name': ' Tractor ',
    'village': 'Bishanpur',
    'dailyRupees': 900,
    'status': 'active',
    'contact': '+919000000000',
  };
  final item = EquipmentListing.fromMap(valid)!;
  if (item.name != 'Tractor') throw StateError('Expected trimmed name');
  for (final change in [
    {'status': 'inactive'},
    {'name': '  '},
    {'village': null},
    {'contact': '123'},
    {'dailyRupees': 0},
    {'dailyRupees': -1},
    {'dailyRupees': 1.5},
    {'dailyRupees': '900'},
    {'dailyRupees': 1000001},
  ]) {
    if (EquipmentListing.fromMap({...valid, ...change}) != null) {
      throw StateError('Accepted invalid listing: $change');
    }
  }

  final now = DateTime(2028, 2, 28, 18);
  final start = DateTime(2028, 2, 28);
  for (final days in [1, 3, 30]) {
    final end = DateTime(2028, 2, 28 + days - 1);
    final quote = item.estimate(start, end, today: now);
    if (quote != (days: days, total: 900 * days)) {
      throw StateError('Wrong estimate: $quote');
    }
  }
  for (final range in [
    (DateTime(2028, 2, 27), start),
    (DateTime(2028, 3, 1), start),
    (start, DateTime(2028, 2, 58)),
  ]) {
    try {
      item.estimate(range.$1, range.$2, today: now);
      throw StateError('Accepted invalid dates: $range');
    } on ArgumentError {
      continue;
    }
  }
}
