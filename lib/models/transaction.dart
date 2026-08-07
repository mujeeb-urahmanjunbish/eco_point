class Transaction {
  final String id;
  final String userId;
  final String type; // 'EARN' or 'REDEEM'
  final int amount;
  final String description;
  final DateTime timestamp;
  final String? txHash;
  final bool verified;

  Transaction({
    required this.id,
    required this.userId,
    required this.type,
    required this.amount,
    required this.description,
    required this.timestamp,
    this.txHash,
    required this.verified,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['_id'] ?? '',
      userId: json['userId'] ?? '',
      type: json['type'] ?? 'EARN',
      amount: json['amount'] ?? 0,
      description: json['description'] ?? '',
      timestamp: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt']) 
          : DateTime.now(),
      txHash: json['txHash'],
      verified: json['verified'] ?? false,
    );
  }
}
