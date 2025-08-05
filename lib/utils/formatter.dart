class AppFormatter {
  const AppFormatter._();

  static String formatDateShort(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
