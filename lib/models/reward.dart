class Reward {
  final String id;
  final String title;
  final int cost;
  final String? description;
  final String? image;

  Reward({
    required this.id,
    required this.title,
    required this.cost,
    this.description,
    this.image,
  });

  factory Reward.fromJson(Map<String, dynamic> json) {
    return Reward(
      id: json['_id'] ?? '',
      title: json['title'] ?? 'Reward',
      cost: json['pointsRequired'] ?? json['cost'] ?? 0,
      description: json['description'],
      image: json['imageUrl'] ?? json['image'],
    );
  }
}
