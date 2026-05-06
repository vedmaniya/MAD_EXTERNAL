import 'package:flutter/foundation.dart';
import '../models/file_model.dart';
import 'file_provider.dart';

enum SyncStatus { idle, syncing, synced, conflict, error }

class SyncConflict {
  final FileModel localFile;
  final FileModel remoteFile;
  final String conflictDescription;

  SyncConflict({
    required this.localFile,
    required this.remoteFile,
    required this.conflictDescription,
  });
}

class SyncProvider extends ChangeNotifier {
  final FileProvider _fileProvider;
  SyncStatus _status = SyncStatus.idle;
  String _message = '';
  List<SyncConflict> _conflicts = [];
  int _syncedCount = 0;
  int _totalToSync = 0;

  SyncProvider(this._fileProvider);

  SyncStatus get status => _status;
  String get message => _message;
  List<SyncConflict> get conflicts => List.unmodifiable(_conflicts);
  int get syncedCount => _syncedCount;
  int get totalToSync => _totalToSync;
  bool get hasConflicts => _conflicts.isNotEmpty;

  // Simulate sync process
  Future<void> simulateSync() async {
    final pendingFiles = _fileProvider.pendingSyncFiles;
    if (pendingFiles.isEmpty) {
      _status = SyncStatus.synced;
      _message = 'All files are up to date!';
      notifyListeners();
      return;
    }

    _status = SyncStatus.syncing;
    _message = 'Syncing files...';
    _syncedCount = 0;
    _totalToSync = pendingFiles.length;
    _conflicts = [];
    notifyListeners();

    for (final file in pendingFiles) {
      await Future.delayed(const Duration(milliseconds: 800));

      // Simulate conflict detection (files with 3+ versions)
      if (file.versions.length >= 3) {
        // Simulate a "remote" version with a different timestamp
        final remoteFile = FileModel(
          id: file.id,
          fileName: file.fileName,
          fileType: file.fileType,
          description: '${file.description} (remote version)',
          isShared: file.isShared,
          createdAt: file.createdAt,
          updatedAt: file.updatedAt.subtract(const Duration(minutes: 5)),
          versions: file.versions.sublist(0, file.versions.length - 1),
          comments: file.comments,
        );

        _conflicts.add(SyncConflict(
          localFile: file,
          remoteFile: remoteFile,
          conflictDescription:
              'File "${file.fileName}" was modified both locally and remotely.',
        ));

        _status = SyncStatus.conflict;
        _message = 'Conflict detected for "${file.fileName}"';
        _syncedCount++;
        notifyListeners();
      } else {
        // No conflict, mark as synced
        await _fileProvider.markAsSynced(file.id);
        _syncedCount++;
        _message = 'Synced ${file.fileName}...';
        notifyListeners();
      }
    }

    if (_conflicts.isEmpty) {
      _status = SyncStatus.synced;
      _message = 'All $_syncedCount files synced successfully!';
    } else {
      _status = SyncStatus.conflict;
      _message = '${_conflicts.length} conflict(s) detected. Please resolve.';
    }
    notifyListeners();
  }

  // Resolve conflict: keep latest
  Future<void> resolveConflictKeepLatest(SyncConflict conflict) async {
    final local = conflict.localFile;
    final remote = conflict.remoteFile;

    // Keep whichever has the latest timestamp
    final keepLocal = local.updatedAt.isAfter(remote.updatedAt);
    final winner = keepLocal ? local : remote;


    await _fileProvider.updateFile(
      id: winner.id,
      fileName: winner.fileName,
      fileType: winner.fileType,
      description: winner.description,
    );
    await _fileProvider.markAsSynced(winner.id);

    _conflicts.remove(conflict);
    if (_conflicts.isEmpty) {
      _status = SyncStatus.synced;
      _message = 'All conflicts resolved!';
    }
    notifyListeners();
  }

  // Resolve conflict: keep both versions
  Future<void> resolveConflictKeepBoth(SyncConflict conflict) async {
    final local = conflict.localFile;

    await _fileProvider.updateFile(
      id: local.id,
      fileName: local.fileName,
      fileType: local.fileType,
      description: '${local.description}\n[Merged remote: ${conflict.remoteFile.description}]',
    );
    await _fileProvider.markAsSynced(local.id);

    _conflicts.remove(conflict);
    if (_conflicts.isEmpty) {
      _status = SyncStatus.synced;
      _message = 'All conflicts resolved!';
    }
    notifyListeners();
  }

  // Reset sync status
  void resetSync() {
    _status = SyncStatus.idle;
    _message = '';
    _conflicts = [];
    _syncedCount = 0;
    _totalToSync = 0;
    notifyListeners();
  }
}
