/// Gönderi zamanını "5 dk önce" biçiminde gösterir.
String timeAgo(DateTime? date) {
  // createdAt, sunucu saati yazılana kadar kısa bir süre null olabilir.
  if (date == null) return 'şimdi';

  final diff = DateTime.now().difference(date);
  if (diff.inMinutes < 1) return 'şimdi';
  if (diff.inHours < 1) return '${diff.inMinutes} dk önce';
  if (diff.inDays < 1) return '${diff.inHours} sa önce';
  if (diff.inDays < 7) return '${diff.inDays} gün önce';

  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(date.day)}.${two(date.month)}.${date.year}';
}
