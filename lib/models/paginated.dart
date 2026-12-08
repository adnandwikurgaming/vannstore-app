/// Respons paginasi Laravel: `data` + `meta` (current_page, last_page).
class Paginated<T> {
  const Paginated({required this.items, required this.currentPage, required this.lastPage});

  final List<T> items;
  final int currentPage;
  final int lastPage;

  bool get hasMore => currentPage < lastPage;

  factory Paginated.fromJson(
    Map<String, dynamic> j,
    T Function(Map<String, dynamic>) fromItem,
  ) {
    final meta = (j['meta'] is Map) ? j['meta'] as Map : const {};
    return Paginated(
      items: ((j['data'] ?? const []) as List)
          .map((e) => fromItem(Map<String, dynamic>.from(e as Map)))
          .toList(),
      currentPage: (meta['current_page'] ?? 1) as int,
      lastPage: (meta['last_page'] ?? 1) as int,
    );
  }
}
