import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../data/models/document_model.dart';
import '../providers/document_provider.dart';

class DocumentsScreen extends ConsumerWidget {
  const DocumentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final documents = ref.watch(documentProvider);

    // Group by category
    final grouped = <DocumentCategory, List<DocumentModel>>{};
    for (final doc in documents) {
      grouped.putIfAbsent(doc.category, () => []).add(doc);
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        title: const Text('Documents'),
        leading: context.canPop()
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_rounded),
                onPressed: () => context.pop(),
              )
            : null,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showUploadSheet(context, ref),
        icon: const Icon(Icons.upload_file_rounded),
        label: const Text('Upload'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: documents.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.folder_open_rounded,
                      size: 64, color: AppColors.textMuted),
                  SizedBox(height: 12),
                  Text(
                    'No documents yet',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(0, 8, 0, 100),
              children: [
                // Summary row
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 8),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.insert_drive_file_rounded,
                                color: AppColors.primaryLight, size: 14),
                            const SizedBox(width: 6),
                            Text(
                              '${documents.length} files',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.success.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.storage_rounded,
                                color: AppColors.success, size: 14),
                            const SizedBox(width: 6),
                            Text(
                              '${documents.fold(0.0, (s, d) => s + d.fileSizeMb).toStringAsFixed(1)} MB',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.success,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Grouped sections
                ...grouped.entries.toList().asMap().entries.map((entry) {
                  final idx = entry.key;
                  final groupEntry = entry.value;
                  return _buildCategorySection(
                      context, ref, groupEntry.key,
                      groupEntry.value, idx);
                }),
              ],
            ),
    );
  }

  Widget _buildCategorySection(BuildContext context, WidgetRef ref,
      DocumentCategory category, List<DocumentModel> docs, int sectionIdx) {
    final color = docs.first.categoryColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: docs.first.categoryLabel,
          actionLabel: '${docs.length} files',
        ),
        ...docs.asMap().entries.map((entry) {
          final idx = entry.key;
          final doc = entry.value;
          return Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: GlassCard(
              padding: const EdgeInsets.all(14),
              borderColor: color.withOpacity(0.2),
              onTap: () {},
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(doc.icon, color: color, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          doc.name,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Text(
                              doc.fileSizeStr,
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.textMuted),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 3,
                              height: 3,
                              decoration: const BoxDecoration(
                                color: AppColors.textMuted,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              AppUtils.formatDate(doc.uploadedAt),
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (doc.isPrivate)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Icon(Icons.lock_outline_rounded,
                          color: AppColors.textMuted.withOpacity(0.6),
                          size: 14),
                    ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert_rounded,
                        color: AppColors.textMuted, size: 18),
                    color: AppColors.cardDarkElevated,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    onSelected: (action) {
                      if (action == 'delete') {
                        ref.read(documentProvider.notifier).removeDocument(doc.id);
                      }
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'view',
                        child: Row(children: [
                          Icon(Icons.visibility_outlined, size: 16, color: AppColors.textSecondary),
                          SizedBox(width: 8),
                          Text('View', style: TextStyle(color: AppColors.textPrimary)),
                        ]),
                      ),
                      const PopupMenuItem(
                        value: 'download',
                        child: Row(children: [
                          Icon(Icons.download_rounded, size: 16, color: AppColors.textSecondary),
                          SizedBox(width: 8),
                          Text('Download', style: TextStyle(color: AppColors.textPrimary)),
                        ]),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(children: [
                          Icon(Icons.delete_outline_rounded, size: 16, color: AppColors.error),
                          SizedBox(width: 8),
                          Text('Delete', style: TextStyle(color: AppColors.error)),
                        ]),
                      ),
                    ],
                  ),
                ],
              ),
            )
                .animate(
                    delay: Duration(
                        milliseconds: sectionIdx * 100 + idx * 50))
                .slideX(begin: 0.1, curve: Curves.easeOut)
                .fade(),
          );
        }),
        const SizedBox(height: 8),
      ],
    );
  }

  void _showUploadSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Upload Document',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _uploadOption(
                  Icons.camera_alt_rounded,
                  'Camera',
                  AppColors.primary,
                  context,
                ),
                const SizedBox(width: 12),
                _uploadOption(
                  Icons.photo_library_rounded,
                  'Gallery',
                  AppColors.accent,
                  context,
                ),
                const SizedBox(width: 12),
                _uploadOption(
                  Icons.picture_as_pdf_rounded,
                  'PDF File',
                  AppColors.error,
                  context,
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _uploadOption(
      IconData icon, String label, Color color, BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$label upload — demo mode'),
              backgroundColor: AppColors.cardDarkElevated,
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
