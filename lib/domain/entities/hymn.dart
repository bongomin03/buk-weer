import 'package:equatable/equatable.dart';

class Hymn extends Equatable {
  const Hymn({
    required this.id,
    required this.number,
    required this.title,
    required this.author,
    required this.category,
    required this.lyrics,
    this.subtitle,
    this.key,
    this.timeSignature,
    this.chorus,
    this.sdaRef,
    this.isFavorite = false,
  });

  final String id;
  final int number;
  final String title;
  final String author;
  final String category;
  final List<String> lyrics;
  final String? subtitle;
  final String? key;
  final String? timeSignature;
  final String? chorus;
  final String? sdaRef;
  final bool isFavorite;

  Hymn copyWith({
    String? id,
    int? number,
    String? title,
    String? author,
    String? category,
    List<String>? lyrics,
    String? subtitle,
    String? key,
    String? timeSignature,
    String? chorus,
    String? sdaRef,
    bool? isFavorite,
  }) {
    return Hymn(
      id: id ?? this.id,
      number: number ?? this.number,
      title: title ?? this.title,
      author: author ?? this.author,
      category: category ?? this.category,
      lyrics: lyrics ?? this.lyrics,
      subtitle: subtitle ?? this.subtitle,
      key: key ?? this.key,
      timeSignature: timeSignature ?? this.timeSignature,
      chorus: chorus ?? this.chorus,
      sdaRef: sdaRef ?? this.sdaRef,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  @override
  List<Object?> get props => [
        id,
        number,
        title,
        author,
        category,
        lyrics,
        subtitle,
        key,
        timeSignature,
        chorus,
        sdaRef,
        isFavorite,
      ];
}
