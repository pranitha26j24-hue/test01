import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'notice_detail_screen.dart';
import 'upload_notice_screen.dart';

class NoticesScreen extends StatefulWidget {
  const NoticesScreen({super.key});

  @override
  State<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends State<NoticesScreen> {
  final _searchCtrl = TextEditingController();
  String _selectedCategory = 'All';
  String _selectedLocation = 'All';
  String? _selectedLanguageFilter;
  DateTime? _fromDate;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _clearFilters() {
    setState(() {
      _searchCtrl.clear();
      _selectedCategory = 'All';
      _selectedLocation = 'All';
      _selectedLanguageFilter = null;
      _fromDate = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final activeLang = state.currentLanguage;
    final query = _searchCtrl.text.trim().toLowerCase();

    final filtered = state.notices.where((n) {
      if (_selectedCategory != 'All' && n.category != _selectedCategory) return false;
      if (_selectedLocation != 'All' && n.location != _selectedLocation) return false;
      if (_selectedLanguageFilter != null) {
        final matchesSource = n.sourceLanguage == _selectedLanguageFilter;
        final hasTrans = state.getCachedTranslation(n.id, _selectedLanguageFilter!) != null;
        if (!matchesSource && !hasTrans) return false;
      }
      if (_fromDate != null) {
        final parsed = DateTime.tryParse(n.createdAt);
        if (parsed != null && parsed.isBefore(_fromDate!)) return false;
      }
      if (query.isNotEmpty) {
        final tr = state.getCachedTranslation(n.id, activeLang.code);
        final hay = '${n.title} ${n.body} ${n.location} ${n.category} ${tr?.translatedTitle ?? ''} ${tr?.translatedBody ?? ''}'
            .toLowerCase();
        if (!hay.contains(query)) return false;
      }
      return true;
    }).toList();

    final hasFilters = _selectedCategory != 'All' ||
        _selectedLocation != 'All' ||
        _selectedLanguageFilter != null ||
        _fromDate != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Community Notices'),
        actions: [
          IconButton(
            tooltip: 'Translate display language',
            onPressed: () async {
              final picked = await showLanguagePickerSheet(
                context,
                currentCode: activeLang.code,
                title: 'Read Notices In',
              );
              if (picked != null) await state.setLanguage(picked);
            },
            icon: const Icon(Icons.translate_rounded),
          ),
          IconButton(
            tooltip: 'Advanced Filters',
            onPressed: () => _openFilterSheet(context, state.availableLocations),
            icon: Badge(
              isLabelVisible: hasFilters,
              child: const Icon(Icons.tune_rounded),
            ),
          ),
        ],
      ),
      floatingActionButton: state.isAdmin
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const UploadNoticeScreen()),
                );
              },
              backgroundColor: AppTheme.brandGreen,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.upload_file_rounded),
              label: const Text('Upload Notice'),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search notices, locations, or topics…',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.clear_rounded),
                      )
                    : null,
              ),
            ),
          ),
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              children: ['All', ...NoticeCategories.all].map((cat) {
                final selected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: selected,
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  ),
                );
              }).toList(),
            ),
          ),
          if (hasFilters)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Showing ${filtered.length} filtered notice(s)',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  TextButton(onPressed: _clearFilters, child: const Text('Reset')),
                ],
              ),
            ),
          Expanded(
            child: filtered.isEmpty
                ? const EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No notices match your filters',
                    subtitle: 'Try clearing a category, language, location, or date filter.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (ctx, i) {
                      final n = filtered[i];
                      final tr = state.getCachedTranslation(n.id, activeLang.code);
                      return Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => NoticeDetailScreen(notice: n),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(15),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(child: CategoryBadge(label: n.category)),
                                    if (n.isUrgent) ...[
                                      const SizedBox(width: 6),
                                      const StatusChip(status: 'Urgent'),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  tr?.translatedTitle ?? n.title,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  tr?.translatedBody ?? n.body,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                                        height: 1.4,
                                      ),
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 12,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.location_on_outlined, size: 14),
                                        const SizedBox(width: 4),
                                        Text(n.location, style: Theme.of(context).textTheme.bodySmall),
                                      ],
                                    ),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.calendar_today_outlined, size: 13),
                                        const SizedBox(width: 4),
                                        Text(n.createdAt, style: Theme.of(context).textTheme.bodySmall),
                                      ],
                                    ),
                                    if (n.attachmentType != 'text')
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            n.attachmentType == 'pdf'
                                                ? Icons.picture_as_pdf_rounded
                                                : Icons.image_rounded,
                                            size: 14,
                                            color: AppTheme.brandBlue,
                                          ),
                                          const SizedBox(width: 3),
                                          Text(
                                            n.attachmentType.toUpperCase(),
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: AppTheme.brandBlue,
                                            ),
                                          ),
                                        ],
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _openFilterSheet(BuildContext context, List<String> locations) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Filter Notices',
                      style: Theme.of(ctx)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedLocation,
                      decoration: const InputDecoration(labelText: 'Location'),
                      items: ['All', ...locations]
                          .map((loc) => DropdownMenuItem(value: loc, child: Text(loc)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) {
                          setModal(() => _selectedLocation = v);
                          setState(() => _selectedLocation = v);
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String?>(
                      initialValue: _selectedLanguageFilter,
                      decoration: const InputDecoration(labelText: 'Available Language'),
                      items: [
                        const DropdownMenuItem(value: null, child: Text('Any language')),
                        ...AppLanguage.supported.map(
                          (l) => DropdownMenuItem(
                            value: l.code,
                            child: Text('${l.nativeName} (${l.name})'),
                          ),
                        ),
                      ],
                      onChanged: (v) {
                        setModal(() => _selectedLanguageFilter = v);
                        setState(() => _selectedLanguageFilter = v);
                      },
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: _fromDate ?? DateTime.now().subtract(const Duration(days: 14)),
                          firstDate: DateTime(2025),
                          lastDate: DateTime(2030),
                        );
                        if (picked != null) {
                          setModal(() => _fromDate = picked);
                          setState(() => _fromDate = picked);
                        }
                      },
                      icon: const Icon(Icons.date_range_rounded),
                      label: Text(
                        _fromDate == null
                            ? 'Published on or after…'
                            : 'From ${_fromDate!.toIso8601String().substring(0, 10)}',
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              _clearFilters();
                              Navigator.of(ctx).pop();
                            },
                            child: const Text('Clear All'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            child: const Text('Apply'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
