import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/file_provider.dart';
import '../providers/sync_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/file_card.dart';
import '../widgets/empty_state_widget.dart';
import 'add_edit_file_screen.dart';
import 'file_details_screen.dart';
import 'shared_files_screen.dart';
import 'search_filter_screen.dart';

class FileListScreen extends StatefulWidget {
  const FileListScreen({super.key});

  @override
  State<FileListScreen> createState() => _FileListScreenState();
}

class _FileListScreenState extends State<FileListScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fabController;
  late Animation<double> _fabScale;

  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fabScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fabController, curve: Curves.elasticOut),
    );
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _fabController.forward();
    });
  }

  @override
  void dispose() {
    _fabController.dispose();
    super.dispose();
  }

  void _navigateToAddFile() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AddEditFileScreen()),
    );
  }

  void _navigateToDetails(String fileId) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => FileDetailsScreen(fileId: fileId)),
    );
  }

  void _navigateToShared() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SharedFilesScreen()),
    );
  }

  void _navigateToSearch() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SearchFilterScreen()),
    );
  }

  void _showSyncDialog() {
    final syncProvider = context.read<SyncProvider>();
    syncProvider.resetSync();

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return ChangeNotifierProvider.value(
          value: syncProvider,
          child: Consumer<SyncProvider>(
            builder: (context, sync, _) {
              return Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppTheme.textHint.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Icon(
                      sync.status == SyncStatus.syncing
                          ? Icons.cloud_sync_rounded
                          : sync.status == SyncStatus.synced
                              ? Icons.cloud_done_rounded
                              : sync.status == SyncStatus.conflict
                                  ? Icons.warning_amber_rounded
                                  : Icons.cloud_upload_rounded,
                      size: 48,
                      color: sync.status == SyncStatus.synced
                          ? AppTheme.successColor
                          : sync.status == SyncStatus.conflict
                              ? AppTheme.warningColor
                              : AppTheme.accentColor,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      sync.status == SyncStatus.idle
                          ? 'Sync Files'
                          : sync.status == SyncStatus.syncing
                              ? 'Syncing...'
                              : sync.status == SyncStatus.synced
                                  ? 'Sync Complete'
                                  : 'Conflicts Detected',
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      sync.message.isNotEmpty
                          ? sync.message
                          : 'Upload pending changes to cloud.',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (sync.status == SyncStatus.syncing) ...[
                      const SizedBox(height: 20),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: sync.totalToSync > 0
                              ? sync.syncedCount / sync.totalToSync
                              : null,
                          backgroundColor: AppTheme.surfaceBg,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                              AppTheme.accentColor),
                          minHeight: 6,
                        ),
                      ),
                    ],
                    if (sync.hasConflicts) ...[
                      const SizedBox(height: 16),
                      ...sync.conflicts.map((conflict) => Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.warningColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color:
                                      AppTheme.warningColor.withOpacity(0.3)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  conflict.conflictDescription,
                                  style: const TextStyle(
                                    color: AppTheme.textPrimary,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () => sync
                                            .resolveConflictKeepLatest(
                                                conflict),
                                        icon: const Icon(
                                            Icons.schedule_rounded,
                                            size: 16),
                                        label: const Text('Keep Latest',
                                            style: TextStyle(fontSize: 12)),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor:
                                              AppTheme.accentColor,
                                          side: const BorderSide(
                                              color: AppTheme.accentColor),
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 8),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () => sync
                                            .resolveConflictKeepBoth(conflict),
                                        icon: const Icon(
                                            Icons.merge_rounded,
                                            size: 16),
                                        label: const Text('Keep Both',
                                            style: TextStyle(fontSize: 12)),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor:
                                              AppTheme.successColor,
                                          side: const BorderSide(
                                              color: AppTheme.successColor),
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 8),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          )),
                    ],
                    const SizedBox(height: 20),
                    if (sync.status == SyncStatus.idle)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => sync.simulateSync(),
                          icon: const Icon(Icons.sync_rounded),
                          label: const Text('Start Sync'),
                        ),
                      ),
                    if (sync.status == SyncStatus.synced)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.check_rounded),
                          label: const Text('Done'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.successColor,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _confirmDelete(String fileId, String fileName) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete File',
            style: TextStyle(color: AppTheme.textPrimary)),
        content: Text(
          'Are you sure you want to delete "$fileName"? This action cannot be undone.',
          style: const TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<FileProvider>().deleteFile(fileId);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$fileName deleted'),
                  backgroundColor: AppTheme.errorColor,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('FileSync'),
        actions: [
          IconButton(
            onPressed: _navigateToSearch,
            icon: const Icon(Icons.search_rounded),
            tooltip: 'Search & Filter',
          ),
          IconButton(
            onPressed: _navigateToShared,
            icon: const Icon(Icons.people_rounded),
            tooltip: 'Shared Files',
          ),
          IconButton(
            onPressed: _showSyncDialog,
            icon: const Icon(Icons.cloud_sync_rounded),
            tooltip: 'Sync',
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.scaffoldBg, Color(0xFF141430)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Consumer<FileProvider>(
            builder: (context, fileProvider, _) {
              final files = fileProvider.files;

              if (files.isEmpty) {
                return EmptyStateWidget(
                  icon: Icons.folder_open_rounded,
                  title: 'No Files Yet',
                  subtitle: 'Tap the + button to create your first file',
                  buttonText: 'Add File',
                  onButtonPressed: _navigateToAddFile,
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.only(top: 8, bottom: 100),
                itemCount: files.length,
                itemBuilder: (context, index) {
                  final file = files[index];
                  return FileCard(
                    file: file,
                    onTap: () => _navigateToDetails(file.id),
                    onShare: () {
                      fileProvider.toggleShare(file.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            file.isShared
                                ? '${file.fileName} is now private'
                                : '${file.fileName} is shared',
                          ),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    onDelete: () =>
                        _confirmDelete(file.id, file.fileName),
                  );
                },
              );
            },
          ),
        ),
      ),
      floatingActionButton: ScaleTransition(
        scale: _fabScale,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: AppTheme.fabShadow,
          ),
          child: FloatingActionButton.extended(
            onPressed: _navigateToAddFile,
            backgroundColor: AppTheme.primaryColor,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add File',
                style: TextStyle(fontWeight: FontWeight.w600)),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
          ),
        ),
      ),
    );
  }
}
