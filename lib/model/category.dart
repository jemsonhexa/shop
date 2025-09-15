import 'package:flutter/material.dart';

enum Categories {
  vegetables,
  fruit,
  meat,
  diary,
  carbs,
  sweets,
  spices,
  convenience,
  hygiene,
  other,
  dairy,
}

class Category {
  const Category(
    this.id,
    this.color,
  ); //here uses positional args so no need for req

  final String id;
  final Color color;
}
