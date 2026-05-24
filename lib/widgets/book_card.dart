import 'package:flutter/material.dart';
import '../models/book.dart';
import '../constants/theme.dart';
import 'book_cover.dart';
import 'star_rating.dart';

class BookCard extends StatelessWidget {
  final Book book;
  final VoidCallback onTap;
  final VoidCallback? onMove;
  final VoidCallback onRemove;

  const BookCard({
    super.key,
    required this.book,
    required this.onTap,
    this.onMove,
    required this.onRemove,
  });

  String _timeAgo(DateTime date) {
    final days = DateTime.now().difference(date).inDays;
    if (days == 0) return 'Today';
    if (days == 1) return 'Yesterday';
    if (days < 7)  return '${days}d ago';
    if (days < 30) return '${days ~/ 7}w ago';
    return '${date.day} ${_monthAbbr(date.month)} ${date.year}';
  }

  String _monthAbbr(int m) =>
      ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][m - 1];

  @override
  Widget build(BuildContext context) {
    final isWishlist = book.collection == Collection.wishlist;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: cardDecoration(),
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BookCover(url: book.cover, title: book.title, width: 66, height: 98),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badge
                  Text(
                    isWishlist ? '♡ WISHLIST' : '📚 LIBRARY',
                    style: sansStyle(
                      size: 9,
                      weight: FontWeight.w600,
                      color: isWishlist ? kAccent : kPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Title
                  Text(
                    book.title,
                    style: serifStyle(size: 14, weight: FontWeight.w600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  // Author
                  Text(
                    book.author,
                    style: sansStyle(size: 12, color: kInkMuted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  StarRating(value: book.rating, size: 14),
                  const SizedBox(height: 6),
                  Text(
                    _timeAgo(book.dateAdded),
                    style: sansStyle(size: 11, color: kInkMuted),
                  ),
                  const SizedBox(height: 8),
                  // Quick actions
                  Wrap(
                    spacing: 6,
                    children: [
                      if (isWishlist && onMove != null)
                        _chip('Move to Library', kPrimary, Colors.white, onMove!),
                      _chip('Remove', kDangerLight, kDanger, onRemove),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, Color bg, Color fg, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(label, style: sansStyle(size: 11, color: fg, weight: FontWeight.w500)),
        ),
      );
}
