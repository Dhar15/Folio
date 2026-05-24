import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../constants/theme.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<LibraryProvider>();
    final isEmpty = p.library.isEmpty && p.wishlist.isEmpty;

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kSurface,
        surfaceTintColor: Colors.transparent,
        title: Text('Reading Stats', style: serifStyle(size: 22, weight: FontWeight.w700)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: kBorder),
        ),
      ),
      body: isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('📊', style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 12),
                  Text('No stats yet', style: serifStyle(size: 18, weight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Text('Add some books to see your reading stats',
                      style: sansStyle(size: 13, color: kInkMuted)),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // ── Summary cards ──────────────────────────────────────
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.5,
                  children: [
                    _StatCard('📚', '${p.library.length}',  'In Library'),
                    _StatCard('🔖', '${p.wishlist.length}', 'Wishlist'),
                    _StatCard('✅', '${p.booksReadThisYear}', 'Read in ${DateTime.now().year}'),
                    _StatCard('✍️', '${p.uniqueAuthors}',   'Unique Authors'),
                  ],
                ),
                const SizedBox(height: 16),

                // ── Top Authors ────────────────────────────────────────
                if (p.authorCounts.isNotEmpty) ...[
                  _SectionCard(
                    title: 'TOP AUTHORS',
                    child: _BarChart(
                      data: p.authorCounts,
                      barColor: kAccent,
                      maxLabel: 'books',
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // ── Favourite Genres ───────────────────────────────────
                if (p.genreCounts.isNotEmpty) ...[
                  _SectionCard(
                    title: 'FAVOURITE GENRES',
                    child: _BarChart(
                      data: p.genreCounts,
                      barColor: kPrimary,
                      maxLabel: 'books',
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // ── Monthly histogram ──────────────────────────────────
                _SectionCard(
                  title: 'BOOKS ADDED — LAST 12 MONTHS',
                  child: _MonthlyChart(data: p.monthlyAdditions),
                ),
              ],
            ),
    );
  }
}

// ── Stat card ─────────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String icon;
  final String value;
  final String label;
  const _StatCard(this.icon, this.value, this.label);

  @override
  Widget build(BuildContext context) => Container(
        decoration: cardDecoration(),
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(icon, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 4),
            Text(value, style: serifStyle(size: 26, weight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(label,
                style: sansStyle(size: 11, color: kInkMuted),
                textAlign: TextAlign.center),
          ],
        ),
      );
}

// ── Section card wrapper ──────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) => Container(
        decoration: cardDecoration(),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: sansStyle(size: 10, weight: FontWeight.w600, color: kInkMuted)
                    .copyWith(letterSpacing: 1.5)),
            const SizedBox(height: 16),
            child,
          ],
        ),
      );
}

// ── Generic horizontal bar chart (authors + genres) ───────────────────────────

class _BarChart extends StatelessWidget {
  final Map<String, int> data;
  final Color barColor;
  final String maxLabel;

  const _BarChart({
    required this.data,
    required this.barColor,
    required this.maxLabel,
  });

  @override
  Widget build(BuildContext context) {
    final maxVal = data.values.fold(0, (a, b) => a > b ? a : b);

    return Column(
      children: data.entries.map((e) {
        final fraction = maxVal > 0 ? e.value / maxVal : 0.0;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(e.key,
                        style: sansStyle(size: 13),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${e.value} ${e.value == 1 ? maxLabel.replaceAll('s', '') : maxLabel}',
                    style: sansStyle(size: 12, color: kInkMuted, weight: FontWeight.w500),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: fraction,
                  backgroundColor: kBorderLight,
                  valueColor: AlwaysStoppedAnimation(barColor),
                  minHeight: 6,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// ── Monthly histogram ─────────────────────────────────────────────────────────

class _MonthlyChart extends StatelessWidget {
  final List<(String, int)> data;
  const _MonthlyChart({required this.data});

  @override
  Widget build(BuildContext context) {
    final maxVal = data.map((d) => d.$2).fold(0, (a, b) => a > b ? a : b);

    return SizedBox(
      height: 110,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: data.map((entry) {
          final label   = entry.$1;
          final count   = entry.$2;
          final barFrac = maxVal > 0 ? count / maxVal : 0.0;

          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (count > 0)
                  Text('$count',
                      style: sansStyle(size: 8, color: kPrimary, weight: FontWeight.w600)),
                const SizedBox(height: 2),
                Container(
                  height: 72 * barFrac + (count > 0 ? 6 : 2),
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: count > 0 ? kPrimary : kBorderLight,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                  ),
                ),
                const SizedBox(height: 4),
                Text(label, style: sansStyle(size: 8, color: kInkMuted)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
