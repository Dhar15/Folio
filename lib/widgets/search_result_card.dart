import 'package:flutter/material.dart';
import '../models/search_result.dart';
import '../constants/theme.dart';
import 'book_cover.dart';

class SearchResultCard extends StatelessWidget {
  final SearchResult result;
  final bool inLibrary;
  final bool inWishlist;
  final VoidCallback onAddToLibrary;
  final VoidCallback onAddToWishlist;

  const SearchResultCard({
    super.key,
    required this.result,
    required this.inLibrary,
    required this.inWishlist,
    required this.onAddToLibrary,
    required this.onAddToWishlist,
  });

  @override
  Widget build(BuildContext context) {
    final meta = [
      if (result.year.isNotEmpty) result.year,
      if (result.pages > 0) '${result.pages}p',
    ].join(' · ');

    return Container(
      decoration: cardDecoration(),
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BookCover(url: result.cover, title: result.title, width: 68, height: 102),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(result.title,
                    style: serifStyle(size: 15, weight: FontWeight.w600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 3),
                Text(
                  [result.author, if (meta.isNotEmpty) meta].join(' · '),
                  style: sansStyle(size: 12, color: kInkMuted),
                ),
                if (result.description.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(result.description,
                      style: sansStyle(size: 12, color: kInkMuted, height: 1.5),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                ],
                if (result.genres.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: result.genres.take(3).map((g) => _genre(g)).toList(),
                  ),
                ],
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    if (inLibrary)
                      _statusBadge('✓ In Library', kPrimary)
                    else
                      _actionBtn('+ Library', kPrimary, Colors.white, onAddToLibrary),
                    if (inWishlist)
                      _statusBadge('✓ Wishlisted', kAccent)
                    else if (!inLibrary)
                      _actionBtn('♡ Wishlist', kSurface, kInk, onAddToWishlist),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _genre(String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: kPrimaryLight,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label, style: sansStyle(size: 10, color: kPrimary, weight: FontWeight.w500)),
      );

  Widget _statusBadge(String label, Color color) =>
      Text(label, style: sansStyle(size: 12, color: color, weight: FontWeight.w600));

  Widget _actionBtn(String label, Color bg, Color fg, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(8),
            border: bg == kSurface ? Border.all(color: kBorder) : null,
          ),
          child: Text(label, style: sansStyle(size: 12, color: fg, weight: FontWeight.w500)),
        ),
      );
}
