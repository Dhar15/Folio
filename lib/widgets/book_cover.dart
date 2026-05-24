import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../constants/theme.dart';

class BookCover extends StatelessWidget {
  final String? url;
  final String title;
  final double width;
  final double height;

  const BookCover({
    super.key,
    this.url,
    required this.title,
    required this.width,
    required this.height,
  });

  String get _initials {
    final words = title.trim().split(' ').where((w) => w.isNotEmpty).take(2);
    return words.map((w) => w[0].toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final hasUrl = url != null && url!.isNotEmpty;
    final isExpanding = width == double.infinity || height == double.infinity;
    final imageChild = hasUrl
            ? CachedNetworkImage(
                imageUrl: url!,
                fit: BoxFit.cover,
                placeholder: (_, __) => _fallback(),
                errorWidget: (_, __, ___) => _fallback(),
              )
            : _fallback();

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: isExpanding
          ? SizedBox.expand(child: imageChild)
          : SizedBox(width: width, height: height, child: imageChild),
    );
  }

  Widget _fallback() => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [kPrimary, kPrimaryDark],
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          _initials,
          style: serifStyle(
            size: 28,
            weight: FontWeight.w700,
            color: const Color(0xFFA8D5A2),
          ),
        ),
      );
}
