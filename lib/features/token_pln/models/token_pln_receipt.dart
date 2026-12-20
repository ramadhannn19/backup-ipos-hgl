class TokenPlnReceipt {
  const TokenPlnReceipt({
    required this.nominal,
    required this.stroomNumber,
    required this.printedAt,
  });

  final String nominal;
  final String stroomNumber;
  final DateTime printedAt;

  String get formattedStroomNumber => stroomNumber.replaceAllMapped(
    RegExp(r'\d{4}(?=\d)'),
    (match) => '${match.group(0)} ',
  );

  String get dateLabel {
    const days = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];

    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${days[printedAt.weekday - 1]}, ${printedAt.day} '
        '${months[printedAt.month - 1]} ${printedAt.year}';
  }

  String get timeLabel =>
      '${printedAt.hour.toString().padLeft(2, '0')}:'
      '${printedAt.minute.toString().padLeft(2, '0')}';
}
