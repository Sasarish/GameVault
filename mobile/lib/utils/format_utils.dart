// Common formatting helper used for several models.

// Date format "25 Dec 2023"
String formatDate(DateTime? date, {String fallback = 'TBA'}) {
  if (date == null) return fallback;
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}