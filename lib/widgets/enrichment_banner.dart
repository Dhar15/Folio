import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../constants/theme.dart';

class EnrichmentBanner extends StatelessWidget {
  const EnrichmentBanner({super.key});

  String _fmtTime(int seconds) {
    if (seconds < 60) return '${seconds}s';
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return s == 0 ? '${m}m' : '${m}m ${s}s';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<LibraryProvider>();
    if (!p.isEnriching) return const SizedBox.shrink();

    final done    = p.enrichTotal - p.enrichRemaining;
    final pct     = p.enrichTotal > 0 ? done / p.enrichTotal : 0.0;
    final etaText = p.enrichRemaining > 0
        ? 'About ${_fmtTime(p.enrichEtaSeconds)} remaining'
        : 'Finishing up…';

    return Container(
      color: kPrimaryDark,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Fetching covers — $done of ${p.enrichTotal} done · $etaText',
                  style: sansStyle(size: 12, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: pct,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation(Colors.white),
              minHeight: 3,
            ),
          ),
        ],
      ),
    );
  }
}