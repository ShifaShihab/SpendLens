class LineItem {
  final String name;
  final double price;
  final List<String> assignedTo; // Friend names (or "Me")

  LineItem({
    required this.name,
    required this.price,
    this.assignedTo = const ['Me'],
  });

  LineItem copyWith({List<String>? assignedTo}) => LineItem(
    name: name,
    price: price,
    assignedTo: assignedTo ?? this.assignedTo,
  );
}

class SplitCalculator {
  /// Equal split across totalParticipants (including "Me")
  static double calculateEqualShare(double total, int totalParticipants) {
    if (totalParticipants <= 0) return total;
    return double.parse((total / totalParticipants).toStringAsFixed(2));
  }

  /// Itemized split with proportional tax/GST distribution
  static Map<String, double> calculateItemizedShares({
    required List<LineItem> items,
    required double tax,
  }) {
    final Map<String, double> subtotals = {};
    double totalSubtotal = 0;

    for (final item in items) {
      if (item.assignedTo.isEmpty) continue;
      final splitPrice = item.price / item.assignedTo.length;
      totalSubtotal += item.price;

      for (final person in item.assignedTo) {
        subtotals[person] = (subtotals[person] ?? 0) + splitPrice;
      }
    }

    if (totalSubtotal == 0) return subtotals;

    // Distribute tax/GST proportionally based on each person's food/item share
    final Map<String, double> finals = {};
    subtotals.forEach((person, amount) {
      final taxShare = tax * (amount / totalSubtotal);
      finals[person] = double.parse((amount + taxShare).toStringAsFixed(2));
    });

    return finals;
  }

  /// Format a clean WhatsApp summary message
  static String buildWhatsAppSummary({
    required String merchant,
    required Map<String, double> shares,
  }) {
    final buffer = StringBuffer();
    buffer.writeln('🧾 *SpendLens Split — $merchant*');
    buffer.writeln('─────────────────────');
    shares.forEach((person, amount) {
      if (person != 'Me') {
        buffer.writeln('• $person: ₹${amount.toStringAsFixed(2)}');
      }
    });
    if (shares.containsKey('Me')) {
      buffer.writeln('─────────────────────');
      buffer.writeln('My share: ₹${shares['Me']!.toStringAsFixed(2)}');
    }
    return buffer.toString();
  }
}
