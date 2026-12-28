import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'class_detail_screen.dart';
import 'registration_history_screen.dart';

class ClassesScreen extends StatefulWidget {
  const ClassesScreen({super.key});

  @override
  State<ClassesScreen> createState() => _ClassesScreenState();
}

class _ClassesScreenState extends State<ClassesScreen> {
  final _searchCtrl = TextEditingController();
  String _selectedCategory = 'All';
  String _selectedLocation = 'All';
  String? _selectedLanguage;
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
      _selectedLanguage = null;
      _fromDate = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final query = _searchCtrl.text.trim().toLowerCase();

    final filtered = state.classes.where((c) {
      if (_selectedCategory != 'All' && c.category != _selectedCategory) return false;
      if (_selectedLocation != 'All' && c.location != _selectedLocation) return false;
      if (_selectedLanguage != null && c.languageCode != _selectedLanguage) return false;
      if (_fromDate != null) {
        final d = DateTime.tryParse(c.startDate);
        if (d != null && d.isBefore(_fromDate!)) return false;
      }
      if (query.isNotEmpty) {
        final hay = '${c.title} ${c.description} ${c.category} ${c.instructorName} ${c.location}'
            .toLowerCase();
        if (!hay.contains(query)) return false;
      }
      return true;
    }).toList();

    final hasFilters = _selectedCategory != 'All' ||
        _selectedLocation != 'All' ||
        _selectedLanguage != null ||
        _fromDate != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Neighbourhood Classes'),
        actions: [
          IconButton(
            tooltip: 'Registration History',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const RegistrationHistoryScreen()),
              );
            },
            icon: const Icon(Icons.history_rounded),
          ),
          IconButton(
            tooltip: 'Filter classes',
            onPressed: () => _openFilterSheet(context, state.availableLocations),
            icon: Badge(
              isLabelVisible: hasFilters,
              child: const Icon(Icons.tune_rounded),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search classes, instructors, or skills…',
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
              children: ['All', ...ClassCategories.all].map((cat) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: _selectedCategory == cat,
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
                      '${filtered.length} class(es) found',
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
                    icon: Icons.school_outlined,
                    title: 'No classes found',
                    subtitle: 'Try adjusting your search or filter selections.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (ctx, i) {
                      final c = filtered[i];
                      final fillRatio = c.totalSeats > 0
                          ? (c.totalSeats - c.availableSeats) / c.totalSeats
                          : 1.0;
                      return Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ClassDetailScreen(communityClass: c),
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
                                    Expanded(child: CategoryBadge(label: c.category)),
                                    Text(
                                      c.fee == 0 ? 'FREE' : '₹${c.fee.toStringAsFixed(0)}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.brandGreen,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  c.title,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'By ${c.instructorName} • ${AppLanguage.byCode(c.languageCode).name}',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: AppTheme.brandBlue,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.schedule_rounded, size: 14),
                                    const SizedBox(width: 5),
                                    Expanded(
                                      child: Text(
                                        c.schedule,
                                        style: Theme.of(context).textTheme.bodySmall,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.location_on_outlined, size: 14),
                                    const SizedBox(width: 5),
                                    Expanded(
                                      child: Text(
                                        '${c.location} • Starts ${c.startDate}',
                                        style: Theme.of(context).textTheme.bodySmall,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: LinearProgressIndicator(
                                          value: fillRatio.clamp(0.0, 1.0),
                                          minHeight: 6,
                                          valueColor: AlwaysStoppedAnimation<Color>(
                                            c.availableSeats <= 3
                                                ? AppTheme.warningAmber
                                                : AppTheme.brandGreen,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      c.availableSeats > 0
                                          ? '${c.availableSeats}/${c.totalSeats} seats open'
                                          : 'Waitlist open',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: c.availableSeats > 0
                                            ? AppTheme.brandGreen
                                            : AppTheme.warningAmber,
                                      ),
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
          builder: (ctx, setModal) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Filter Classes',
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
                    initialValue: _selectedLanguage,
                    decoration: const InputDecoration(labelText: 'Teaching Language'),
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
                      setModal(() => _selectedLanguage = v);
                      setState(() => _selectedLanguage = v);
                    },
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: _fromDate ?? DateTime.now(),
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
                          ? 'Starting on or after…'
                          : 'Starts from ${_fromDate!.toIso8601String().substring(0, 10)}',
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
          ),
        );
      },
    );
  }
}
