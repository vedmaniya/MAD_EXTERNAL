import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/file_provider.dart';
import '../utils/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/file_card.dart';
import '../widgets/empty_state_widget.dart';
import 'file_details_screen.dart';

class SearchFilterScreen extends StatefulWidget {
  const SearchFilterScreen({super.key});

  @override
  State<SearchFilterScreen> createState() => _SearchFilterScreenState();
}

class _SearchFilterScreenState extends State<SearchFilterScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final provider = context.read<FileProvider>();
    _searchController.text = provider.searchQuery;
  }

  @override
  void dispose() {
    // Clear filters when leaving
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Don't clear if already disposed
    });
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            context.read<FileProvider>().clearFilters();
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back_ios_rounded),
        ),
        title: const Text('Search & Filter'),
        actions: [
          TextButton(
            onPressed: () {
              _searchController.clear();
              context.read<FileProvider>().clearFilters();
            },
            child: const Text('Clear All',
                style: TextStyle(color: AppTheme.accentColor)),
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
          child: Consumer<FileProvider>(
            builder: (context, provider, _) {
              final files = provider.files;

              return Column(
                children: [
                  // Search Bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppTheme.inputBg,
                        borderRadius: AppTheme.inputRadius,
                        border: Border.all(
                            color: AppTheme.surfaceBg, width: 1.5),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) => provider.searchFiles(val),
                        style: const TextStyle(
                            color: AppTheme.textPrimary, fontSize: 15),
                        decoration: InputDecoration(
                          hintText: 'Search by filename...',
                          prefixIcon: const Icon(Icons.search_rounded,
                              color: AppTheme.textHint),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    provider.searchFiles('');
                                  },
                                  icon: const Icon(Icons.close_rounded,
                                      color: AppTheme.textSecondary),
                                )
                              : null,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                        ),
                      ),
                    ),
                  ),

                  // Type Filter
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('File Type',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            )),
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: Helpers.filterTypes.map((type) {
                              final isSelected =
                                  provider.filterType == type;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: FilterChip(
                                  label: Text(type),
                                  selected: isSelected,
                                  onSelected: (_) =>
                                      provider.setFilterType(type),
                                  selectedColor: AppTheme.primaryColor,
                                  backgroundColor: AppTheme.surfaceBg,
                                  checkmarkColor: Colors.white,
                                  labelStyle: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : AppTheme.textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Share Filter
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Visibility',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            )),
                        const SizedBox(height: 8),
                        Row(
                          children: Helpers.shareFilters.map((filter) {
                            final isSelected =
                                provider.filterShared == filter;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: Text(filter),
                                selected: isSelected,
                                onSelected: (_) =>
                                    provider.setFilterShared(filter),
                                selectedColor: AppTheme.accentColor,
                                backgroundColor: AppTheme.surfaceBg,
                                checkmarkColor: Colors.white,
                                labelStyle: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : AppTheme.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),
                  Divider(color: AppTheme.surfaceBg.withOpacity(0.5)),

                  // Results Count
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Row(
                      children: [
                        Text(
                          '${files.length} result(s)',
                          style: const TextStyle(
                            color: AppTheme.textHint,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Results
                  Expanded(
                    child: files.isEmpty
                        ? const EmptyStateWidget(
                            icon: Icons.search_off_rounded,
                            title: 'No Results',
                            subtitle: 'Try a different search or filter.',
                          )
                        : ListView.builder(
                            itemCount: files.length,
                            itemBuilder: (context, index) {
                              final file = files[index];
                              return FileCard(
                                file: file,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => FileDetailsScreen(
                                          fileId: file.id),
                                    ),
                                  );
                                },
                                onShare: () =>
                                    provider.toggleShare(file.id),
                                onDelete: () =>
                                    provider.deleteFile(file.id),
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
