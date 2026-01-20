class TransactionModel {
  final int? id;
  final int totalAmount;
  final String date; // Format ISO8601 string dari database

  TransactionModel({this.id, required this.totalAmount, required this.date});

  factory TransactionModel.fromMap(Map<String, dynamic> json) =>
      TransactionModel(
        id: json['id'],
        totalAmount: json['total_amount'],
        date: json['date'],
      );
}
