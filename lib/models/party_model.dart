import 'package:flutter/material.dart';

class PartyModel {
  final String id;
  final String name;
  final String symbol;
  final String? imagePath; // local image path (optional). If provided, image shows instead of symbol.
  final String description;
  final Color color;
  int votes;

  PartyModel({
    required this.id,
    required this.name,
    required this.symbol,
    this.imagePath,
    required this.description,
    required this.color,
    this.votes = 0,
  });

  double getPercentage(int totalVotes) {
    if (totalVotes == 0) return 0;
    return (votes / totalVotes) * 100;
  }
}