class ExportResult {
  final String filePath;
  final int total;
  final int added;
  final DateTime month;

  const ExportResult({
    required this.filePath,
    required this.total,
    required this.added,
    required this.month,
  });
}
