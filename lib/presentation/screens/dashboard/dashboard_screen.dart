
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/routes/page_transitions.dart';
import '../../../core/widgets/error_view.dart';

import '../../providers/auth_provider.dart';
import '../../providers/evidence_provider.dart';
import '../../providers/capture_provider.dart';

import '../../widgets/evidence_card.dart';
import '../../widgets/glass_background.dart';
import '../../widgets/glass_card.dart';

import '../capture/test_kit_selection_screen.dart';
import '../history/history_screen.dart';
import '../history/deleted_evidence_screen.dart';
import '../login/login_screen.dart';
import 'evidence_detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _selectionMode = false;
  final Set<String> _selectedRecordIds = {};

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<EvidenceProvider>().load();
      }
    });
  }

  void _startNewCapture() {
    Navigator.of(context).push(
      SlideFadeRoute(
        page: ChangeNotifierProvider(
          create: (_) => CaptureProvider(),
          child: const TestKitSelectionScreen(),
        ),
      ),
    );
  }

  void _openHistory() {
    Navigator.of(context).push(
      SlideFadeRoute(page: const HistoryScreen()),
    );
  }

  void _openArchive() {
    Navigator.of(context).push(
      SlideFadeRoute(page: const DeletedEvidenceScreen()),
    );
  }

  void _toggleSelectionMode() {
    setState(() {
      _selectionMode = !_selectionMode;
      _selectedRecordIds.clear();
    });
  }

  void _toggleRecord(String id) {
    setState(() {
      if (_selectedRecordIds.contains(id)) {
        _selectedRecordIds.remove(id);
      } else {
        _selectedRecordIds.add(id);
      }
    });
  }

  void _selectAll(List<dynamic> records) {
    setState(() {
      if (_selectedRecordIds.length == records.length) {
        _selectedRecordIds.clear();
      } else {
        _selectedRecordIds
          ..clear()
          ..addAll(records.map((record) => record.id as String));
      }
    });
  }

  Future<void> _confirmDeleteSelected() async {
    if (_selectedRecordIds.isEmpty) return;

    final idsToDelete = List<String>.from(_selectedRecordIds);
    final officer = context.read<AuthProvider>().officer;

    if (officer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Officer session not found. Please log in again.',
          ),
        ),
      );
      return;
    }

    final reasonController = TextEditingController();

    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Archive Selected Evidence'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${idsToDelete.length} evidence record(s) will be moved '
              'to the permanent archive.',
            ),
            const SizedBox(height: 16),
            const Text(
              'Reason for archiving',
              style: TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Enter the reason for archiving...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final value = reasonController.text.trim();

              if (value.isEmpty) return;

              Navigator.pop(dialogContext, value);
            },
            child: const Text('Archive'),
          ),
        ],
      ),
    );

    reasonController.dispose();

    if (reason == null || !mounted) return;

    try {
      final provider = context.read<EvidenceProvider>();

      for (final id in idsToDelete) {
        await provider.deleteRecord(
          id,
          deletedBy: officer,
          reason: reason,
        );
      }

      if (!mounted) return;

      setState(() {
        _selectedRecordIds.clear();
        _selectionMode = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${idsToDelete.length} evidence record(s) archived successfully.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not archive evidence: $e'),
        ),
      );
    }
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text(
          'Are you sure you want to end this session?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Sign Out',
              style: TextStyle(
                color: AppColors.positive,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await context.read<AuthProvider>().logout();

        if (!mounted) return;

        Navigator.of(context).pushAndRemoveUntil(
          SlideFadeRoute(page: const LoginScreen()),
          (route) => false,
        );
      } catch (_) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Sign out failed. Please try again.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final officer = context.watch<AuthProvider>().officer;
    final evidence = context.watch<EvidenceProvider>();
    final recent = evidence.records.take(5).toList();

    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: GlassBackground(
        child: RefreshIndicator(
          color: AppColors.accent,
          onRefresh: () => context.read<EvidenceProvider>().load(),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _DashboardHeader(
                  officerName: officer?.fullName ?? 'Officer',
                  rank: officer?.rank ?? '',
                  onLogout: _confirmLogout,
                ),
              ),

              // EVIDENCE STATISTICS

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    20, 22, 20, 0,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          icon: Icons.folder_copy_outlined,
                          label: 'Total Records',
                          value: '${evidence.totalCount}',
                          color: AppColors.accentLight,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.today_outlined,
                          label: 'Today',
                          value: '${evidence.todayCount}',
                          color: AppColors.successOnDark,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.assignment_late_outlined,
                          label: 'Positive',
                          value: '${evidence.positiveCount}',
                          color: AppColors.dangerOnDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // NEW EVIDENCE CAPTURE

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    20, 22, 20, 0,
                  ),
                  child: _NewCaptureCta(
                    onTap: _startNewCapture,
                  ),
                ),
              ),

              // EVIDENCE SECTION HEADER

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    20, 30, 20, 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Evidence Records',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textOnDark,
                                  ),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  'Recently captured field evidence',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textMutedOnDark,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          if (!_selectionMode)
                            PopupMenuButton<String>(
                              tooltip: 'Evidence options',
                              onSelected: (value) {
                                if (value == 'history') {
                                  _openHistory();
                                }

                                if (value == 'archive') {
                                  _openArchive();
                                }

                                if (value == 'select') {
                                  _toggleSelectionMode();
                                }
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(
                                  value: 'history',
                                  child: Text('View all evidence'),
                                ),
                                PopupMenuItem(
                                  value: 'archive',
                                  child: Text('Permanent archive'),
                                ),
                                PopupMenuItem(
                                  value: 'select',
                                  child: Text('Select records'),
                                ),
                              ],
                              icon: const Icon(
                                Icons.more_horiz_rounded,
                                color: AppColors.textOnDark,
                              ),
                            ),
                        ],
                      ),

                      if (_selectionMode)
                        Wrap(
                          crossAxisAlignment:
                              WrapCrossAlignment.center,
                          children: [
                            TextButton(
                              onPressed: recent.isEmpty
                                  ? null
                                  : () => _selectAll(recent),
                              style: TextButton.styleFrom(
                                foregroundColor:
                                    AppColors.accentLight,
                              ),
                              child: Text(
                                _selectedRecordIds.length ==
                                        recent.length
                                    ? 'Deselect'
                                    : 'Select All',
                              ),
                            ),
                            TextButton(
                              onPressed: _selectedRecordIds.isEmpty
                                  ? null
                                  : _confirmDeleteSelected,
                              style: TextButton.styleFrom(
                                foregroundColor:
                                    AppColors.dangerOnDark,
                              ),
                              child: Text(
                                'Archive (${_selectedRecordIds.length})',
                              ),
                            ),
                            IconButton(
                              tooltip: 'Cancel selection',
                              onPressed: _toggleSelectionMode,
                              icon: const Icon(
                                Icons.close,
                                color: AppColors.textOnDark,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),

              // RECENT EVIDENCE

              _RecentEvidenceList(
                status: evidence.status,
                evidenceProvider: evidence,
                selectionMode: _selectionMode,
                selectedIds: _selectedRecordIds,
                onToggleRecord: _toggleRecord,
              ),

              const SliverToBoxAdapter(
                child: SizedBox(height: 30),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ======================================================
// DASHBOARD HEADER
// ======================================================

class _DashboardHeader extends StatelessWidget {
  final String officerName;
  final String rank;
  final VoidCallback onLogout;

  const _DashboardHeader({
    required this.officerName,
    required this.rank,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.glassGradient,
        border: Border(
          bottom: BorderSide(
            color: AppColors.glassBorder,
          ),
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(24),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.of(context).padding.top + 18,
        20,
        28,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 54,
                width: 54,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: AppColors.accentLight,
                    width: 1.5,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/images/police-logo.webp',
                    width: 54,
                    height: 54,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.shield_rounded,
                        color: AppColors.primary,
                        size: 32,
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(width: 13),

              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'FIELDTRACE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'DIGITAL FIELD DRUG EVIDENCE MANAGEMENT SYSTEM',
                      style: TextStyle(
                        color: AppColors.accentLight,
                        fontSize: 8.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ],
                ),
              ),

              IconButton(
                onPressed: onLogout,
                tooltip: 'Sign out',
                icon: const Icon(
                  Icons.logout_rounded,
                  color: Colors.white,
                ),
              ),
            ],
          ),

          const SizedBox(height: 26),

          Container(
            height: 1,
            color: Colors.white.withValues(alpha: 0.16),
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              const Icon(
                Icons.verified_user_outlined,
                color: AppColors.accentLight,
                size: 19,
              ),

              const SizedBox(width: 9),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      officerName,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      rank.isEmpty
                          ? 'Authorized Field Officer'
                          : rank,
                      style: const TextStyle(
                        color: AppColors.textMutedOnDark,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.negative.withValues(
                    alpha: 0.18,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.successOnDark.withValues(
                      alpha: 0.35,
                    ),
                  ),
                ),
                child: const Text(
                  'OFFICER SESSION',
                  style: TextStyle(
                    color: AppColors.successOnDark,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ======================================================
// GLASS STATISTICS CARD
// ======================================================

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: 15,
      padding: const EdgeInsets.symmetric(
        vertical: 17,
        horizontal: 8,
      ),
      child: Column(
        children: [
          Container(
            height: 36,
            width: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: color.withValues(alpha: 0.20),
              ),
            ),
            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 23,
              color: AppColors.textOnDark,
            ),
          ),

          const SizedBox(height: 3),

          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.textMutedOnDark,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// GOLD EVIDENCE CAPTURE BUTTON
// ======================================================

class _NewCaptureCta extends StatelessWidget {
  final VoidCallback onTap;

  const _NewCaptureCta({
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            gradient: AppColors.goldGradient,
            borderRadius: BorderRadius.circular(18),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(19),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: AppColors.primaryDark.withValues(
                        alpha: 0.10,
                      ),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(
                      Icons.add_a_photo_rounded,
                      color: AppColors.primaryDark,
                      size: 25,
                    ),
                  ),

                  const SizedBox(width: 15),

                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'New Evidence Capture',
                          style: TextStyle(
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Start a new field evidence record',
                          style: TextStyle(
                            color: AppColors.primaryDark,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: AppColors.primaryDark,
                    size: 17,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ======================================================
// RECENT EVIDENCE LIST
// ======================================================

class _RecentEvidenceList extends StatelessWidget {
  final LoadStatus status;
  final EvidenceProvider evidenceProvider;
  final bool selectionMode;
  final Set<String> selectedIds;
  final ValueChanged<String> onToggleRecord;

  const _RecentEvidenceList({
    required this.status,
    required this.evidenceProvider,
    required this.selectionMode,
    required this.selectedIds,
    required this.onToggleRecord,
  });

  @override
  Widget build(BuildContext context) {
    if (status == LoadStatus.loading) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: Center(
            child: CircularProgressIndicator(
              color: AppColors.accentLight,
            ),
          ),
        ),
      );
    }

    if (status == LoadStatus.error) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Card(
            color: AppColors.surface,
            child: ErrorView(
              message: evidenceProvider.errorMessage ??
                  'Could not load evidence records.',
              onRetry: () => evidenceProvider.load(),
            ),
          ),
        ),
      );
    }

    final recent = evidenceProvider.records.take(5).toList();

    if (recent.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: GlassCard(
            borderRadius: 16,
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 32,
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 42,
                  color: AppColors.accentLight,
                ),

                SizedBox(height: 12),

                Text(
                  'No Evidence Yet',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textOnDark,
                  ),
                ),

                SizedBox(height: 6),

                Text(
                  'Records captured in the field will appear here for quick review.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textMutedOnDark,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final record = recent[index];
            final isSelected = selectedIds.contains(record.id);

            return Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child: Row(
                children: [
                  if (selectionMode)
                    Checkbox(
                      value: isSelected,
                      activeColor: AppColors.accent,
                      checkColor: AppColors.primaryDark,
                      side: const BorderSide(
                        color: AppColors.textMutedOnDark,
                      ),
                      onChanged: (_) {
                        onToggleRecord(record.id);
                      },
                    ),

                  Expanded(
                    child: EvidenceCard(
                      record: record,
                      onTap: () {
                        if (selectionMode) {
                          onToggleRecord(record.id);
                        } else {
                          Navigator.of(context).push(
                            SlideFadeRoute(
                              page: EvidenceDetailScreen(
                                record: record,
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            );
          },
          childCount: recent.length,
        ),
      ),
    );
  }
}
