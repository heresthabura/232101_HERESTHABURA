import 'category.dart';

class TransactionModel {
  final int? id;
  final int categoryId;
  final String title;
  final double amount;
  final String? description;
  final String date;
  final CategoryModel? category;

  TransactionModel({
    this.id,
    required this.categoryId,
    required this.title,
    required this.amount,
    this.description,
    required this.date,
    this.category,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'],
      categoryId: json['category_id'],
      title: json['title'],
      amount: double.parse(json['amount'].toString()),
      description: json['description'],
      date: json['date'] is String
          ? json['date'].toString().substring(0, 10)
          : json['date'].toString(),
      category: json['category'] != null
          ? CategoryModel.fromJson(json['category'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category_id': categoryId.toString(),
      'title': title,
      'amount': amount.toString(),
      'description': description ?? '',
      'date': date,
    };
  }
}
