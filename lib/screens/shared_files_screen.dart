import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/file_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/file_card.dart';
import '../widgets/empty_state_widget.dart';
import 'file_details_screen.dart';

class SharedFilesScreen extends StatelessWidget {
  const SharedFilesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Shared Files'),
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
              final sharedFiles = fileProvider.files.where((f) => f.isShared).toList();

              if (sharedFiles.isEmpty) {
                return const EmptyStateWidget(
                  icon: Icons.people_outline_rounded,
                  title: 'No Shared Files',
                  subtitle: 'Files you share will appear here.',
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.only(top: 8, bottom: 20),
                itemCount: sharedFiles.length,
                itemBuilder: (context, index) {
                  final file = sharedFiles[index];
                  return FileCard(
                    file: file,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => FileDetailsScreen(fileId: file.id),
                        ),
                      );
                    },
                    onShare: () {
                      fileProvider.toggleShare(file.id);
                    },
                    onDelete: () {
                      fileProvider.deleteFile(file.id);
                    },
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
