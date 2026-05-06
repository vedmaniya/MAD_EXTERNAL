import 'package:hive/hive.dart';

part 'file_model.g.dart';

@HiveType(typeId: 0)
class FileModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String fileName;
  @HiveField(2)
  String fileType;

  @HiveField(3)
  String description;

  @HiveField(4)
  bool isShared;

  @HiveField(5)
  DateTime createdAt;

  @HiveField(6)
  DateTime updatedAt;

  @HiveField(7)
  List<VersionModel> versions;

  @HiveField(8)
  List<CommentModel> comments;

  @HiveField(9)
  bool pendingSync;

  FileModel({
    required this.id,
    required this.fileName,
    required this.fileType,
    required this.description,
    this.isShared = false,
    required this.createdAt,
    required this.updatedAt,
    List<VersionModel>? versions,
    List<CommentModel>? comments,
    this.pendingSync = false,
  })  : versions = versions ?? [],
        comments = comments ?? [];

  FileModel copyWith({
    String? fileName,
    String? fileType,
    String? description,
    bool? isShared,
    DateTime? updatedAt,
    List<VersionModel>? versions,
    List<CommentModel>? comments,
    bool? pendingSync,
  }) {
    return FileModel(
      id: id,
      fileName: fileName ?? this.fileName,
      fileType: fileType ?? this.fileType,
      description: description ?? this.description,
      isShared: isShared ?? this.isShared,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      versions: versions ?? this.versions,
      comments: comments ?? this.comments,
      pendingSync: pendingSync ?? this.pendingSync,
    );
  }
}

@HiveType(typeId: 1)
class VersionModel extends HiveObject {
  @HiveField(0)
  final int versionNumber;

  @HiveField(1)
  final DateTime timestamp;

  @HiveField(2)
  final String changeDescription;

  @HiveField(3)
  final String fileName;

  @HiveField(4)
  final String fileType;

  VersionModel({
    required this.versionNumber,
    required this.timestamp,
    required this.changeDescription,
    required this.fileName,
    required this.fileType,
  });
}

@HiveType(typeId: 2)
class CommentModel extends HiveObject {
  @HiveField(0)
  final String commentText;

  @HiveField(1)
  final DateTime timestamp;

  @HiveField(2)
  final String authorName;

  CommentModel({
    required this.commentText,
    required this.timestamp,
    required this.authorName,
  });
}
