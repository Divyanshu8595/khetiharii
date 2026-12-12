import 'package:flutter/material.dart';

import '../models/equipment_listing.dart';

class EquipmentScreen extends StatelessWidget {
  const EquipmentScreen({super.key, required this.listings});

  final Stream<List<EquipmentListing>> listings;

  Future<void> _quote(BuildContext context, EquipmentListing item) async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: now,
      lastDate: DateTime(now.year + 1, now.month, now.day),
      helpText:
          'Select 1–${EquipmentListing.maxDays} days, including both dates',
    );
    if (range == null || !context.mounted) return;

    final today = DateTime.now();
    final ({int days, int total}) quote;
    try {
      quote = item.estimate(range.start, range.end, today: today);
    } on ArgumentError catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message.toString())),
      );
      return;
    }
    final dates = MaterialLocalizations.of(context);
    final start = dates.formatShortDate(range.start);
    final end = dates.formatShortDate(range.end);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(item.name),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$start – $end'),
            Text(
                '₹${item.dailyRupees} × ${quote.days} ${quote.days == 1 ? 'day' : 'days'} = ₹${quote.total}'),
            const SizedBox(height: 12),
            const Text(
                'Estimate only. Contact the owner to confirm availability and final cost.'),
            SelectableText(item.contact),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Equipment rentals')),
        body: StreamBuilder<List<EquipmentListing>>(
          stream: listings,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                  child: Text('Could not load equipment. Reopen to retry.'));
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final items = snapshot.requireData;
            if (items.isEmpty) {
              return const Center(child: Text('No equipment listed yet.'));
            }
            return ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return Card(
                  child: ListTile(
                    title: Text(item.name),
                    subtitle: Text(
                        '${item.village} · ₹${item.dailyRupees}/day\nChoose dates for an estimate'),
                    isThreeLine: true,
                    trailing: const Icon(Icons.date_range),
                    onTap: () => _quote(context, item),
                  ),
                );
              },
            );
          },
        ),
      );
}
