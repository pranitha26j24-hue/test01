import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';

IconData categoryIcon(String category) {
  switch (category) {
    case 'Education':
      return Icons.school_rounded;
    case 'Health':
      return Icons.local_hospital_rounded;
    case 'Employment':
      return Icons.work_rounded;
    case 'Events':
      return Icons.celebration_rounded;
    case 'Government Announcements':
      return Icons.account_balance_rounded;
    case 'Community Activities':
      return Icons.volunteer_activism_rounded;
    case 'Computer Training':
      return Icons.computer_rounded;
    case 'Language Learning':
      return Icons.translate_rounded;
    case 'Cooking':
      return Icons.restaurant_rounded;
    case 'Arts':
      return Icons.palette_rounded;
    case 'Music':
      return Icons.music_note_rounded;
    case 'Dance':
      return Icons.directions_run_rounded;
    case 'Skill Development':
      return Icons.handyman_rounded;
    default:
      return Icons.article_rounded;
  }
}

Color categoryColor(String category) {
  switch (category) {
    case 'Health':
    case 'Cooking':
    case 'Community Activities':
      return AppTheme.brandGreen;
    case 'Government Announcements':
    case 'Computer Training':
    case 'Education':
      return AppTheme.brandBlue;
    case 'Employment':
    case 'Skill Development':
      return const Color(0xFF0E7490);
    case 'Events':
    case 'Music':
    case 'Dance':
      return const Color(0xFFB45309);
    case 'Arts':
    case 'Language Learning':
      return const Color(0xFF6D28D9);
    default:
      return AppTheme.brandBlue;
  }
}

class CategoryBadge extends StatelessWidget {
  final String label;
  final bool compact;

  const CategoryBadge({super.key, required this.label, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final color = categoryColor(label);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(categoryIcon(label), size: compact ? 12 : 14, color: color),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: compact ? 11 : 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case 'Confirmed':
      case 'Verified':
        color = AppTheme.brandGreen;
        break;
      case 'Attended':
        color = AppTheme.brandBlue;
        break;
      case 'Waitlisted':
      case 'Pending':
        color = AppTheme.warningAmber;
        break;
      case 'Cancelled':
      case 'Urgent':
        color = AppTheme.dangerRed;
        break;
      default:
        color = AppTheme.brandBlue;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: AppTheme.brandBlue.withValues(alpha: 0.1),
              child: Icon(icon, size: 30, color: AppTheme.brandBlue),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<String?> showLanguagePickerSheet(
  BuildContext context, {
  required String currentCode,
  String title = 'Select Language',
}) {
  return showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (ctx) {
      return SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                title,
                style: Theme.of(ctx)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            for (final lang in AppLanguage.supported)
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                leading: CircleAvatar(
                  backgroundColor: lang.code == currentCode
                      ? AppTheme.brandBlue
                      : AppTheme.brandGreen.withValues(alpha: 0.14),
                  foregroundColor: lang.code == currentCode
                      ? Colors.white
                      : AppTheme.brandGreen,
                  child: Text(
                    lang.code.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                title: Text(
                  '${lang.nativeName} (${lang.name})',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                trailing: lang.code == currentCode
                    ? const Icon(Icons.check_circle_rounded, color: AppTheme.brandGreen)
                    : null,
                onTap: () => Navigator.of(ctx).pop(lang.code),
              ),
          ],
        ),
      );
    },
  );
}

class AttachmentPreviewCard extends StatelessWidget {
  final String type;
  final String? name;
  final String? path;
  final int? sizeBytes;

  const AttachmentPreviewCard({
    super.key,
    required this.type,
    this.name,
    this.path,
    this.sizeBytes,
  });

  String _formatSize(int? bytes) {
    if (bytes == null || bytes <= 0) return '';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  @override
  Widget build(BuildContext context) {
    if (type == 'text' || (name == null && path == null)) {
      return const SizedBox.shrink();
    }
    final isImage = type == 'image';
    final canRenderFile =
        isImage && !kIsWeb && path != null && path!.isNotEmpty && File(path!).existsSync();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: (isImage ? AppTheme.brandGreen : AppTheme.dangerRed)
                      .withValues(alpha: 0.14),
                  child: Icon(
                    isImage ? Icons.image_rounded : Icons.picture_as_pdf_rounded,
                    color: isImage ? AppTheme.brandGreen : AppTheme.dangerRed,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name ?? (isImage ? 'Image attachment' : 'PDF document'),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${isImage ? "Image" : "PDF Document"} ${_formatSize(sizeBytes)}'.trim(),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (canRenderFile) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(path!),
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
