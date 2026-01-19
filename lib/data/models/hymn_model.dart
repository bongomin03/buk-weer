import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/hymn.dart';

class HymnModel extends Hymn {
  const HymnModel({
    required super.id,
    required super.number,
    required super.title,
    required super.author,
    required super.category,
    required super.lyrics,
    super.subtitle,
    super.key,
    super.timeSignature,
    super.chorus,
    super.sdaRef,
    super.isFavorite,
  });
  // Convert Hymn entity to HymnModel
  factory HymnModel.fromEntity(Hymn hymn) {
    return HymnModel(
      id: hymn.id,
      number: hymn.number,
      title: hymn.title,
      author: hymn.author,
      category: hymn.category,
      lyrics: hymn.lyrics,
      subtitle: hymn.subtitle,
      key: hymn.key,
      timeSignature: hymn.timeSignature,
      chorus: hymn.chorus,
      sdaRef: hymn.sdaRef,
      isFavorite: hymn.isFavorite,
    );
  }

  // Convert Firestore DocumentSnapshot to HymnModel
  factory HymnModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return HymnModel(
      id: doc.id,
      number: data['number'] as int? ?? 0,
      title: data['title'] as String? ?? '',
      author: data['author'] as String? ?? '',
      category: data['category'] as String? ?? '',
      lyrics: (data['lyrics'] as List<dynamic>?)?.cast<String>() ?? [],
      subtitle: data['subtitle'] as String?,
      key: data['key'] as String?,
      timeSignature: data['timeSignature'] as String?,
      chorus: data['chorus'] as String?,
      sdaRef: data['sdaRef'] as String?,
      isFavorite: data['isFavorite'] as bool? ?? false,
    );
  }

  // Convert Map to HymnModel (for syncing queued operations)
  factory HymnModel.fromMap(Map<String, dynamic> data) {
    return HymnModel(
      id: data['id'] as String? ?? '',
      number: data['number'] as int? ?? 0,
      title: data['title'] as String? ?? '',
      author: data['author'] as String? ?? '',
      category: data['category'] as String? ?? '',
      lyrics: (data['lyrics'] as List<dynamic>?)?.cast<String>() ?? [],
      subtitle: data['subtitle'] as String?,
      key: data['key'] as String?,
      timeSignature: data['timeSignature'] as String?,
      chorus: data['chorus'] as String?,
      sdaRef: data['sdaRef'] as String?,
      isFavorite: data['isFavorite'] as bool? ?? false,
    );
  }

  // Convert HymnModel to Firestore Map
  Map<String, dynamic> toFirestore() {
    return {
      'number': number,
      'title': title,
      'author': author,
      'category': category,
      'lyrics': lyrics,
      if (subtitle != null) 'subtitle': subtitle,
      if (key != null) 'key': key,
      if (timeSignature != null) 'timeSignature': timeSignature,
      if (chorus != null) 'chorus': chorus,
      if (sdaRef != null) 'sdaRef': sdaRef,
      'isFavorite': isFavorite,
    };
  }

  @override
  HymnModel copyWith({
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
    return HymnModel(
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
}
