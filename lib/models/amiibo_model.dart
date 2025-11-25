class Amiibo {
  final String name;
  final String gameSeries;
  final String imageUrl;
  final String head;
  final Map<String, dynamic> raw;

  Amiibo({
    required this.name,
    required this.gameSeries,
    required this.imageUrl,
    required this.head,
    this.raw = const {},
  });

  factory Amiibo.fromJson(Map<String, dynamic> json) {
    return Amiibo(
      name: json['name'],
      gameSeries: json['gameSeries'],
      imageUrl: json['image'],
      head: json['head'],
      raw: Map<String, dynamic>.from(json),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Amiibo && other.head == head;
  }

  @override
  int get hashCode => head.hashCode;
}
