import 'package:flutter/material.dart';

/// The playful card colours of the redesign: soft fill plus a deeper shade of
/// the same hue for text and small details on it.
class Pastel {
  const Pastel(this.fill, this.deep);

  final Color fill;
  final Color deep;
}

class Pastels {
  Pastels._();

  static const lavender = Pastel(Color(0xFFE6DDF8), Color(0xFF6B4FC8));
  static const mint = Pastel(Color(0xFFDDF3EA), Color(0xFF1F8A5F));
  static const butter = Pastel(Color(0xFFFFF1C7), Color(0xFF9A6B00));
  static const sky = Pastel(Color(0xFFD6ECFF), Color(0xFF1F5FBF));

  /// Cards in a list take these in turn.
  static const cycle = [lavender, mint, butter, sky];

  static Pastel at(int index) => cycle[index % cycle.length];

  static const ink = Color(0xFF14161C);
  static const muted = Color(0xFF6B7385);
  static const page = Color(0xFFF6F8FB);
}
