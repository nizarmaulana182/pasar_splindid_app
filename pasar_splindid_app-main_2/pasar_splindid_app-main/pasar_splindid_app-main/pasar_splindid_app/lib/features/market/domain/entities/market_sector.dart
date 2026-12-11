class MarketSector {
  const MarketSector({
    this.id,
    this.stallNumber,
    required this.category,
    required this.title,
    required this.count,
    required this.zone,
    required this.image,
    required this.detail,
    required this.products,
  });

  final String? id;
  final int? stallNumber;
  final String category;
  final String title;
  final String count;
  final String zone;
  final String image;
  final String detail;
  final List<String> products;
}
