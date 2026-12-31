import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/routes/page_transitions.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/error_view.dart';
import '../../../domain/enums/analysis_result.dart';
import '../../providers/evidence_provider.dart';
import '../../widgets/evidence_card.dart';
import '../dashboard/evidence_detail_screen.dart';

/// Redesigned, searchable evidence history — search by case number, kit,
/// officer, or hash fragment, plus quick result/category filter chips.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EvidenceProvider>().load();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final evidence = context.watch<EvidenceProvider>();
    final categories =
        evidence.records.map((r) => r.testKit.category).toSet().toList()
          ..sort();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Evidence History')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => context.read<EvidenceProvider>().setSearchQuery(v),
              decoration: InputDecoration(
                hintText: 'Search by case number, kit, officer, or hash…',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchController.clear();
                          context.read<EvidenceProvider>().setSearchQuery('');
                          setState(() {});
                        },
                      )
                    : null,
              ),
              onSubmitted: (_) => setState(() {}),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _FilterChip(
                  label: 'All Results',
                  selected: evidence.resultFilter == null,
                  onTap: () => context.read<EvidenceProvider>().setResultFilter(null),
                ),
                const SizedBox(width: 8),
                for (final result in [
                  AnalysisResult.positive,
                  AnalysisResult.negative,
                  AnalysisResult.inconclusive,
                ]) ...[
                  _FilterChip(
                    label: result.label,
                    selected: evidence.resultFilter == result,
                    color: result.color,
                    onTap: () =>
                        context.read<EvidenceProvider>().setResultFilter(result),
                  ),
                  const SizedBox(width: 8),
                ],
                if (categories.isNotEmpty) ...[
                  Container(
                    width: 1,
                    height: 22,
                    color: AppColors.divider,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                  const SizedBox(width: 4),
                  for (final category in categories) ...[
                    _FilterChip(
                      label: category,
                      selected: evidence.kitCategoryFilter == category,
                      onTap: () => context
                          .read<EvidenceProvider>()
                          .setCategoryFilter(
                              evidence.kitCategoryFilter == category ? null : category),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(child: _ResultsList(evidence: evidence)),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? AppColors.primary;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: activeColor,
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppColors.textPrimary,
        fontWeight: FontWeight.w600,
        fontSize: 12.5,
      ),
      backgroundColor: AppColors.surface,
      side: BorderSide(color: selected ? activeColor : AppColors.border),
    );
  }
}

class _ResultsList extends StatelessWidget {
  final EvidenceProvider evidence;
  const _ResultsList({required this.evidence});

  @override
  Widget build(BuildContext context) {
    if (evidence.status == LoadStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (evidence.status == LoadStatus.error) {
      return ErrorView(
        message: evidence.errorMessage ?? 'Something went wrong.',
        onRetry: () => evidence.load(),
      );
    }

    final results = evidence.filteredRecords;

    if (results.isEmpty) {
      return const EmptyState(
        icon: Icons.search_off_rounded,
        title: 'No Matching Records',
        subtitle: 'Try adjusting your search terms or filters.',
      );
    }

    return RefreshIndicator(
      onRefresh: () => evidence.load(),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        itemCount: results.length,
        itemBuilder: (context, index) {
          final record = results[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: EvidenceCard(
              record: record,
              onTap: () {
                Navigator.of(context).push(
                  SlideFadeRoute(page: EvidenceDetailScreen(record: record)),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
