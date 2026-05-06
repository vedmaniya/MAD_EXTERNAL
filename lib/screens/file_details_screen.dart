import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/file_provider.dart';
import '../models/file_model.dart';
import '../utils/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/version_tile.dart';
import '../widgets/comment_tile.dart';
import '../widgets/empty_state_widget.dart';
import 'add_edit_file_screen.dart';

class FileDetailsScreen extends StatefulWidget {
  final String fileId;

  const FileDetailsScreen({super.key, required this.fileId});

  @override
  State<FileDetailsScreen> createState() => _FileDetailsScreenState();
}

class _FileDetailsScreenState extends State<FileDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _commentController = TextEditingController();
  final _authorController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _authorController.text = 'User';
  }

  @override
  void dispose() {
    _tabController.dispose();
    _commentController.dispose();
    _authorController.dispose();
    super.dispose();
  }

  void _addComment(FileProvider provider) {
    if (_commentController.text.trim().isEmpty) return;

    provider.addComment(
      fileId: widget.fileId,
      commentText: _commentController.text.trim(),
      authorName: _authorController.text.trim().isEmpty
          ? 'Anonymous'
          : _authorController.text.trim(),
    );
    _commentController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Comment added!'),
        backgroundColor: AppTheme.successColor,
      ),
    );
  }

  void _showAddCommentSheet(FileProvider provider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.textHint.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Add Comment',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _authorController,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: const InputDecoration(
                hintText: 'Your name',
                prefixIcon: Icon(Icons.person_rounded, color: AppTheme.textHint),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _commentController,
              style: const TextStyle(color: AppTheme.textPrimary),
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Write your comment...',
                prefixIcon: Padding(
                  padding: EdgeInsets.only(bottom: 40),
                  child:
                      Icon(Icons.chat_rounded, color: AppTheme.textHint),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () {
                  _addComment(provider);
                  Navigator.pop(ctx);
                },
                icon: const Icon(Icons.send_rounded, size: 20),
                label: const Text('Post Comment'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FileProvider>(
      builder: (context, provider, _) {
        final file = provider.getFileById(widget.fileId);
        if (file == null) {
          return Scaffold(
            body: EmptyStateWidget(
              icon: Icons.error_outline_rounded,
              title: 'File Not Found',
              subtitle: 'This file may have been deleted.',
              buttonText: 'Go Back',
              onButtonPressed: () => Navigator.pop(context),
            ),
          );
        }

        final typeColor = AppTheme.getFileColor(file.fileType);

        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back_ios_rounded),
            ),
            title: Text(file.fileName),
            actions: [
              IconButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          AddEditFileScreen(fileId: widget.fileId),
                    ),
                  );
                },
                icon: const Icon(Icons.edit_rounded),
                tooltip: 'Edit File',
              ),
              IconButton(
                onPressed: () => provider.toggleShare(file.id).then((_) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(file.isShared
                          ? '${file.fileName} is now private'
                          : '${file.fileName} is shared'),
                    ),
                  );
                }),
                icon: Icon(
                  file.isShared ? Icons.lock_open_rounded : Icons.share_rounded,
                ),
                tooltip: file.isShared ? 'Make Private' : 'Share',
              ),
            ],
          ),
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.scaffoldBg, Color(0xFF141430)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // File Info Header
                  Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: AppTheme.cardGradient,
                      borderRadius: AppTheme.cardRadius,
                      boxShadow: AppTheme.cardShadow,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: typeColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Icon(
                            AppTheme.getFileIcon(file.fileType),
                            color: typeColor,
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: typeColor.withOpacity(0.15),
                                      borderRadius: AppTheme.chipRadius,
                                    ),
                                    child: Text(
                                      Helpers.getFileTypeLabel(file.fileType),
                                      style: TextStyle(
                                        color: typeColor,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  if (file.isShared) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        gradient: AppTheme.primaryGradient,
                                        borderRadius: AppTheme.chipRadius,
                                      ),
                                      child: const Text(
                                        'Shared',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                file.description,
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 13,
                                  height: 1.4,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Icon(Icons.calendar_today_rounded,
                                      size: 12, color: AppTheme.textHint),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Created ${Helpers.formatDate(file.createdAt)}',
                                    style: const TextStyle(
                                        color: AppTheme.textHint,
                                        fontSize: 11),
                                  ),
                                  const SizedBox(width: 12),
                                  const Icon(Icons.update_rounded,
                                      size: 12, color: AppTheme.textHint),
                                  const SizedBox(width: 4),
                                  Text(
                                    Helpers.formatTimeAgo(file.updatedAt),
                                    style: const TextStyle(
                                        color: AppTheme.textHint,
                                        fontSize: 11),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Tab Bar
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceBg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      indicator: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      indicatorSize: TabBarIndicatorSize.tab,
                      labelColor: Colors.white,
                      unselectedLabelColor: AppTheme.textSecondary,
                      labelStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      dividerColor: Colors.transparent,
                      tabs: [
                        Tab(text: 'Info'),
                        Tab(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('Versions'),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 1),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${file.versions.length}',
                                  style: const TextStyle(fontSize: 11),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Tab(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('Comments'),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 1),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${file.comments.length}',
                                  style: const TextStyle(fontSize: 11),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Tab Views
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        // Info Tab
                        _buildInfoTab(file),
                        // Versions Tab
                        _buildVersionsTab(file),
                        // Comments Tab
                        _buildCommentsTab(file, provider),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoTab(FileModel file) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          _infoRow(Icons.badge_rounded, 'File ID', file.id.substring(0, 8)),
          _infoRow(Icons.text_fields_rounded, 'File Name', file.fileName),
          _infoRow(Icons.category_rounded, 'File Type',
              Helpers.getFileTypeLabel(file.fileType)),
          _infoRow(Icons.description_rounded, 'Description', file.description),
          _infoRow(Icons.share_rounded, 'Sharing',
              file.isShared ? 'Shared' : 'Private'),
          _infoRow(Icons.calendar_today_rounded, 'Created',
              Helpers.formatDateTime(file.createdAt)),
          _infoRow(Icons.update_rounded, 'Last Updated',
              Helpers.formatDateTime(file.updatedAt)),
          _infoRow(Icons.history_rounded, 'Versions',
              '${file.versions.length} version(s)'),
          _infoRow(Icons.chat_rounded, 'Comments',
              '${file.comments.length} comment(s)'),
          _infoRow(Icons.cloud_upload_rounded, 'Sync Status',
              file.pendingSync ? 'Pending' : 'Synced'),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surfaceBg.withOpacity(0.4),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.primaryLight),
          const SizedBox(width: 12),
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.textHint,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVersionsTab(FileModel file) {
    if (file.versions.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.history_rounded,
        title: 'No Versions',
        subtitle: 'Version history will appear here when you update the file.',
      );
    }

    final versions = file.versions.reversed.toList();
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: versions.length,
      itemBuilder: (context, index) {
        return VersionTile(
          version: versions[index],
          isLatest: index == 0,
        );
      },
    );
  }

  Widget _buildCommentsTab(FileModel file, FileProvider provider) {
    return Column(
      children: [
        Expanded(
          child: file.comments.isEmpty
              ? const EmptyStateWidget(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: 'No Comments',
                  subtitle: 'Be the first to add a comment!',
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: file.comments.length,
                  itemBuilder: (context, index) {
                    final comments = file.comments.reversed.toList();
                    return CommentTile(comment: comments[index]);
                  },
                ),
        ),
        // Add Comment Button
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.cardBg,
            border: Border(
              top: BorderSide(
                  color: AppTheme.surfaceBg.withOpacity(0.5), width: 1),
            ),
          ),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _showAddCommentSheet(provider),
              icon: const Icon(Icons.add_comment_rounded, size: 20),
              label: const Text('Add Comment'),
            ),
          ),
        ),
      ],
    );
  }
}
