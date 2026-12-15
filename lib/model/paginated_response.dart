class PaginatedResponse<T> {
  final List<T> items;
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final bool hasNextPage;

  PaginatedResponse({
    required this.items,
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.hasNextPage,
  });

  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    final rawList = json['data'] as List? ?? [];
    final itemsList = rawList.map((e) => fromJsonT(e as Map<String, dynamic>)).toList();
    
    final page = json['page'] ?? 1;
    final totalPagesCount = json['total_pages'] ?? 1;
    final totalCount = json['total_items'] ?? itemsList.length;

    return PaginatedResponse<T>(
      items: itemsList,
      currentPage: page,
      totalPages: totalPagesCount,
      totalItems: totalCount,
      hasNextPage: json['has_next'] ?? (page < totalPagesCount),
    );
  }
}
