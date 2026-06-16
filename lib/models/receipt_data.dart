/// Structured data extracted from a receipt photo by the model.
class ReceiptItem {
  ReceiptItem({required this.name, this.price});

  final String name;
  final double? price;

  factory ReceiptItem.fromJson(Map<String, dynamic> json) {
    return ReceiptItem(
      name: json['name']?.toString() ?? '',
      price: (json['price'] as num?)?.toDouble(),
    );
  }
}

class ReceiptData {
  ReceiptData({this.store, this.date, this.total, this.items = const []});

  final String? store;
  final String? date;
  final double? total;
  final List<ReceiptItem> items;

  factory ReceiptData.fromJson(Map<String, dynamic> json) {
    return ReceiptData(
      store: json['store']?.toString(),
      date: json['date']?.toString(),
      total: (json['total'] as num?)?.toDouble(),
      items: (json['items'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(ReceiptItem.fromJson)
          .toList(),
    );
  }
}
