import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/file_model.dart';

class FileProvider extends ChangeNotifier {
  List<FileModel> _files = [];
  List<FileModel> _filteredFiles = [];
  String _searchQuery = '';
  String _filterType = 'All';
  String _filterShared = 'All'; // All, Shared, Personal
  bool _isLoading = false;

  final Box<FileModel> _fileBox;
  final _uuid = const Uuid();

  FileProvider(this._fileBox) {
    _loadFiles();
  }

  // Getters
  List<FileModel> get files => _filteredFiles.isEmpty && _searchQuery.isEmpty && _filterType == 'All' && _filterShared == 'All'
      ? List.unmodifiable(_files)
      : List.unmodifiable(_filteredFiles);
  List<FileModel> get allFiles => List.unmodifiable(_files);
  List<FileModel> get sharedFiles => _files.where((f) => f.isShared).toList();
  String get searchQuery => _searchQuery;
  String get filterType => _filterType;
  String get filterShared => _filterShared;
  bool get isLoading => _isLoading;

  void _loadFiles() {
    _files = _fileBox.values.toList();
    _files.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    _applyFilters();
    notifyListeners();
  }

  // Add File
  Future<String?> addFile({
    required String fileName,
    required String fileType,
    required String description,
  }) async {
    // Check for duplicate names
    final duplicate = _files.any(
      (f) => f.fileName.toLowerCase() == fileName.toLowerCase(),
    );
    if (duplicate) {
      return 'A file with this name already exists.';
    }

    final now = DateTime.now();
    final file = FileModel(
      id: _uuid.v4(),
      fileName: fileName,
      fileType: fileType,
      description: description,
      createdAt: now,
      updatedAt: now,
      versions: [
        VersionModel(
          versionNumber: 1,
          timestamp: now,
          changeDescription: 'Initial version created.',
          fileName: fileName,
          fileType: fileType,
        ),
      ],
      pendingSync: true,
    );

    await _fileBox.put(file.id, file);
    _files.insert(0, file);
    _applyFilters();
    notifyListeners();
    return null; // success
  }

  // Update File
  Future<String?> updateFile({
    required String id,
    required String fileName,
    required String fileType,
    required String description,
  }) async {
    final index = _files.indexWhere((f) => f.id == id);
    if (index == -1) return 'File not found.';

    // Check for duplicate names (excluding this file)
    final duplicate = _files.any(
      (f) => f.id != id && f.fileName.toLowerCase() == fileName.toLowerCase(),
    );
    if (duplicate) {
      return 'A file with this name already exists.';
    }

    final oldFile = _files[index];
    final now = DateTime.now();

    // Build change description
    final changes = <String>[];
    if (oldFile.fileName != fileName) changes.add('Name changed to "$fileName"');
    if (oldFile.fileType != fileType) changes.add('Type changed to "$fileType"');
    if (oldFile.description != description) changes.add('Description updated');
    final changeDesc = changes.isEmpty ? 'File updated' : changes.join(', ');

    final newVersion = VersionModel(
      versionNumber: oldFile.versions.length + 1,
      timestamp: now,
      changeDescription: changeDesc,
      fileName: fileName,
      fileType: fileType,
    );

    final updatedFile = FileModel(
      id: id,
      fileName: fileName,
      fileType: fileType,
      description: description,
      isShared: oldFile.isShared,
      createdAt: oldFile.createdAt,
      updatedAt: now,
      versions: [...oldFile.versions, newVersion],
      comments: oldFile.comments,
      pendingSync: true,
    );

    await _fileBox.put(id, updatedFile);
    _files[index] = updatedFile;
    _applyFilters();
    notifyListeners();
    return null;
  }

  // Delete File
  Future<void> deleteFile(String id) async {
    await _fileBox.delete(id);
    _files.removeWhere((f) => f.id == id);
    _applyFilters();
    notifyListeners();
  }

  // Toggle Share
  Future<void> toggleShare(String id) async {
    final index = _files.indexWhere((f) => f.id == id);
    if (index == -1) return;

    final file = _files[index];
    final updatedFile = FileModel(
      id: file.id,
      fileName: file.fileName,
      fileType: file.fileType,
      description: file.description,
      isShared: !file.isShared,
      createdAt: file.createdAt,
      updatedAt: DateTime.now(),
      versions: file.versions,
      comments: file.comments,
      pendingSync: true,
    );

    await _fileBox.put(id, updatedFile);
    _files[index] = updatedFile;
    _applyFilters();
    notifyListeners();
  }

  // Add Comment
  Future<void> addComment({
    required String fileId,
    required String commentText,
    required String authorName,
  }) async {
    final index = _files.indexWhere((f) => f.id == fileId);
    if (index == -1) return;

    final file = _files[index];
    final comment = CommentModel(
      commentText: commentText,
      timestamp: DateTime.now(),
      authorName: authorName,
    );

    final updatedFile = FileModel(
      id: file.id,
      fileName: file.fileName,
      fileType: file.fileType,
      description: file.description,
      isShared: file.isShared,
      createdAt: file.createdAt,
      updatedAt: file.updatedAt,
      versions: file.versions,
      comments: [...file.comments, comment],
      pendingSync: file.pendingSync,
    );

    await _fileBox.put(file.id, updatedFile);
    _files[index] = updatedFile;
    _applyFilters();
    notifyListeners();
  }

  // Search Files
  void searchFiles(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  // Set Filter Type
  void setFilterType(String type) {
    _filterType = type;
    _applyFilters();
    notifyListeners();
  }

  // Set Filter Shared
  void setFilterShared(String shared) {
    _filterShared = shared;
    _applyFilters();
    notifyListeners();
  }

  // Clear Filters
  void clearFilters() {
    _searchQuery = '';
    _filterType = 'All';
    _filterShared = 'All';
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    var result = List<FileModel>.from(_files);

    // Search filter
    if (_searchQuery.isNotEmpty) {
      result = result.where((f) =>
        f.fileName.toLowerCase().contains(_searchQuery.toLowerCase())
      ).toList();
    }

    // Type filter
    if (_filterType != 'All') {
      result = result.where((f) =>
        f.fileType.toLowerCase() == _filterType.toLowerCase()
      ).toList();
    }

    // Shared filter
    if (_filterShared == 'Shared') {
      result = result.where((f) => f.isShared).toList();
    } else if (_filterShared == 'Personal') {
      result = result.where((f) => !f.isShared).toList();
    }

    _filteredFiles = result;
  }

  // Get file by ID
  FileModel? getFileById(String id) {
    try {
      return _files.firstWhere((f) => f.id == id);
    } catch (_) {
      return null;
    }
  }

  // Get pending sync files
  List<FileModel> get pendingSyncFiles =>
      _files.where((f) => f.pendingSync).toList();

  // Mark file as synced
  Future<void> markAsSynced(String id) async {
    final index = _files.indexWhere((f) => f.id == id);
    if (index == -1) return;

    final file = _files[index];
    final updatedFile = FileModel(
      id: file.id,
      fileName: file.fileName,
      fileType: file.fileType,
      description: file.description,
      isShared: file.isShared,
      createdAt: file.createdAt,
      updatedAt: file.updatedAt,
      versions: file.versions,
      comments: file.comments,
      pendingSync: false,
    );

    await _fileBox.put(id, updatedFile);
    _files[index] = updatedFile;
    notifyListeners();
  }
}
