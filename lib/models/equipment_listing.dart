class EquipmentListing {
  const EquipmentListing._(
      this.name, this.village, this.dailyRupees, this.contact);

  final String name;
  final String village;
  final int dailyRupees;
  final String contact;

  static EquipmentListing? fromMap(Map<String, dynamic> data) {
    final name = data['name'];
    final village = data['village'];
    final rate = data['dailyRupees'];
    final phone = data['contact'];
    if (data['status'] != 'active' ||
        name is! String ||
        name.trim().isEmpty ||
        village is! String ||
        village.trim().isEmpty ||
        rate is! int ||
        rate < 1 ||
        rate > 1000000 ||
        phone is! String ||
        !RegExp(r'^\+91[6-9][0-9]{9}$').hasMatch(phone)) {
      return null;
    }
    return EquipmentListing._(name.trim(), village.trim(), rate, phone);
  }

  static const maxDays = 30;

  ({int days, int total}) estimate(DateTime start, DateTime end,
      {required DateTime today}) {
    // Count calendar dates, independent of clock time and daylight saving.
    DateTime date(DateTime d) => DateTime.utc(d.year, d.month, d.day);
    final days = date(end).difference(date(start)).inDays + 1;
    if (date(start).isBefore(date(today)) || days < 1 || days > maxDays) {
      throw ArgumentError('Choose 1–$maxDays days starting today or later.');
    }
    return (days: days, total: dailyRupees * days);
  }
}
