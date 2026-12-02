String formatKes(Object? value) {
  final amount = num.tryParse('$value');
  if (amount == null) return 'KES ${value ?? 0}';

  final parts = amount.toStringAsFixed(2).split('.');
  final whole = parts[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => ',',
  );
  return parts[1] == '00' ? 'KES $whole' : 'KES $whole.${parts[1]}';
}

String formatDate(Object? value) {
  final date = DateTime.tryParse('$value');
  if (date == null) return value?.toString() ?? '';

  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${date.day.toString().padLeft(2, '0')} '
      '${months[date.month - 1]} ${date.year}';
}

String formatRelativeTime(Object? value) {
  final date = DateTime.tryParse('$value');
  if (date == null) return value?.toString() ?? '';

  final difference = DateTime.now().difference(date.toLocal());
  if (difference.isNegative || difference.inDays >= 7) {
    return formatDate(date);
  }
  if (difference.inDays > 0) return '${difference.inDays}d ago';
  if (difference.inHours > 0) return '${difference.inHours}h ago';
  if (difference.inMinutes > 0) return '${difference.inMinutes}m ago';
  return 'Just now';
}
