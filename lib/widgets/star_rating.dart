import 'package:flutter/material.dart';
import '../constants/theme.dart';

class StarRating extends StatefulWidget {
  final int value;
  final double size;
  final ValueChanged<int>? onChanged; // null = read-only

  const StarRating({
    super.key,
    required this.value,
    this.size = 20,
    this.onChanged,
  });

  @override
  State<StarRating> createState() => _StarRatingState();
}

class _StarRatingState extends State<StarRating> {
  int _hover = 0;

  @override
  Widget build(BuildContext context) {
    final active = _hover > 0 ? _hover : widget.value;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final star = i + 1;
        return GestureDetector(
          onTap: widget.onChanged == null
              ? null
              : () => widget.onChanged!(star == widget.value ? 0 : star),
          child: MouseRegion(
            onEnter:  (_) { if (widget.onChanged != null) setState(() => _hover = star); },
            onExit:   (_) { if (widget.onChanged != null) setState(() => _hover = 0); },
            child: Icon(
              Icons.star_rounded,
              size:  widget.size,
              color: active >= star ? kAccent : kBorder,
            ),
          ),
        );
      }),
    );
  }
}
