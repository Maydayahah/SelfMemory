class MemoryEntry {
  const MemoryEntry({
    required this.id,
    required this.title,
    required this.note,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String note;
  final DateTime createdAt;
}
