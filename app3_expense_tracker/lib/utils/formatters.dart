/// Money is stored in kobo (int), so sums have no decimal rounding errors.
const int maxKobo = 100000000000; // ₦1,000,000,000

/// Reads "1500", "1,500" or "1500.50". Returns null for anything else,
/// including zero, negatives, NaN, Infinity and amounts above the limit.
int? parseAmount(String text) {
  final match = RegExp(r'^(\d{1,3}(?:,\d{3})+|\d+)(?:\.(\d{1,2}))?$')
      .firstMatch(text.trim());
  if (match == null) return null;

  final naira = int.tryParse(match[1]!.replaceAll(',', ''));
  if (naira == null || naira > maxKobo ~/ 100) return null;

  final kobo = naira * 100 + int.parse((match[2] ?? '').padRight(2, '0'));
  return kobo > 0 && kobo <= maxKobo ? kobo : null;
}

/// 150000000 becomes "₦1,500,000.00".
String formatMoney(int kobo) {
  final value = kobo.abs();
  final naira = (value ~/ 100)
      .toString()
      .replaceAll(RegExp(r'\B(?=(\d{3})+(?!\d))'), ',');
  final cents = (value % 100).toString().padLeft(2, '0');
  return '${kobo < 0 ? '-' : ''}₦$naira.$cents';
}

String formatDate(DateTime date) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}
