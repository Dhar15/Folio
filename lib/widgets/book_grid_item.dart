import 'package:flutter/material.dart';
import '../models/book.dart';
import '../constants/theme.dart';
import 'book_cover.dart';
import 'star_rating.dart';

class BookGridItem extends StatelessWidget {
  final Book book;
  final VoidCallback onTap;
  final VoidCallback? onMove;
  final VoidCallback onRemove;

  const BookGridItem({
    super.key,
    required this.book,
    required this.onTap,
    this.onMove,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final isWishlist = book.collection == Collection.wishlist;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kBorder),
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Cover ──────────────────────────────────────────────────
            Expanded(
              child:
                Stack(
                children: [
                Positioned.fill(
                  child: BookCover(
                    url: book.cover,
                    title: book.title,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                ),               
                  // Collection badge
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: isWishlist
                            ? kAccent.withOpacity(0.92)
                            : kPrimary.withOpacity(0.92),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        isWishlist ? '♡' : '📚',
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                  ),
                  // Long-press context menu trigger
                  Positioned(
                    top: 6,
                    right: 6,
                    child: GestureDetector(
                      onTap: () => _showMenu(context),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.black45,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(Icons.more_vert, size: 14, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Metadata ───────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    book.title,
                    style: serifStyle(size: 12, weight: FontWeight.w600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    book.author,
                    style: sansStyle(size: 10, color: kInkMuted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  StarRating(value: book.rating, size: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: kSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: kBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
            if (book.collection == Collection.wishlist && onMove != null)
              _menuItem(context, Icons.library_add_outlined, 'Move to Library', kPrimary, onMove!),
            _menuItem(
              context,
              Icons.delete_outline,
              'Remove from Collection',
              kDanger,
              onRemove,
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _menuItem(
    BuildContext context,
    IconData icon,
    String label,
    Color color,
    VoidCallback action,
  ) =>
      ListTile(
        leading: Icon(icon, color: color),
        title: Text(label, style: sansStyle(size: 14, color: color)),
        onTap: () {
          Navigator.pop(context);
          action();
        },
      );
}
