class PageResponse<T> {
  final List<T> content;
  final int currentPage;
  final int totalPages;
  final int pageSize;
  final int totalElements;
  final bool first;
  final bool last;
  final bool hasNext;
  final bool hasPrevious;

  PageResponse({
    required this.content,
    required this.currentPage,
    required this.totalPages,
    required this.pageSize,
    required this.totalElements,
    required this.first,
    required this.last,
    required this.hasNext,
    required this.hasPrevious,
  });
}