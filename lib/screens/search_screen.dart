import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/search_result.dart';
import '../providers/library_provider.dart';
import '../services/api/book_search_service.dart';
import '../constants/theme.dart';
import '../widgets/search_result_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

enum _SearchState { idle, loading, done, error }

class _SearchScreenState extends State<SearchScreen> {
  final _controller   = TextEditingController();
  final _searchService = BookSearchService();

  Timer?         _debounce;
  _SearchState   _state   = _SearchState.idle;
  List<SearchResult> _results = [];
  String         _lastQuery = '';

  // ── Debounce config ───────────────────────────────────────────────────────
  // Fires 600ms after the user stops typing; minimum 2 characters.
  // This mirrors how Google / Amazon handle live search: not every keystroke,
  // but fast enough to feel instant after a natural pause.
  static const _debounceDuration = Duration(milliseconds: 600);
  static const _minQueryLength   = 2;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onTextChanged(String value) {
    _debounce?.cancel();
    if (value.trim().length < _minQueryLength) {
      if (_state != _SearchState.idle) {
        setState(() { _state = _SearchState.idle; _results = []; });
      }
      return;
    }
    _debounce = Timer(_debounceDuration, () => _search(value.trim()));
  }

  Future<void> _search(String query) async {
    setState(() { _state = _SearchState.loading; _lastQuery = query; });
    try {
      final results = await _searchService.search(query);
      if (mounted) setState(() { _results = results; _state = _SearchState.done; });
    } catch (_) {
      if (mounted) setState(() { _state = _SearchState.error; });
    }
  }

  Future<void> _handleAdd(
    SearchResult result,
    LibraryProvider provider,
    bool toLibrary,
  ) async {
    final status = toLibrary
        ? await provider.addToLibrary(result)
        : await provider.addToWishlist(result);
    if (!mounted) return;
    final msg = status == AddResult.added
        ? '"${result.title}" added ${toLibrary ? "to library" : "to wishlist"}'
        : 'Already in your collection';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: kPrimary,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
    setState(() {}); // refresh badge states
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LibraryProvider>();

    bool inLib(SearchResult r)  =>
        provider.library.any((b)  => r.isSameBook(b.title, b.author));
    bool inWish(SearchResult r) =>
        provider.wishlist.any((b) => r.isSameBook(b.title, b.author));

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kSurface,
        surfaceTintColor: Colors.transparent,
        title: Text('Search', style: serifStyle(size: 22, weight: FontWeight.w700)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: kBorder),
        ),
      ),
      body: Column(
        children: [
          // ── Search input ───────────────────────────────────────────────
          Container(
            color: kSurface,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: TextField(
              controller: _controller,
              onChanged: _onTextChanged,
              autofocus: false,
              style: sansStyle(size: 15),
              decoration: InputDecoration(
                hintText: 'Title, author, or ISBN…',
                hintStyle: sansStyle(size: 15, color: kInkMuted),
                prefixIcon: const Icon(Icons.search, color: kInkMuted),
                suffixIcon: _controller.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: kInkMuted, size: 18),
                        onPressed: () {
                          _controller.clear();
                          _debounce?.cancel();
                          setState(() { _state = _SearchState.idle; _results = []; });
                        },
                      )
                    : _state == _SearchState.loading
                        ? const Padding(
                            padding: EdgeInsets.all(12),
                            child: SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: kPrimary),
                            ),
                          )
                        : null,
              ),
            ),
          ),

          // ── Hint bar ───────────────────────────────────────────────────
          if (_state == _SearchState.idle && _controller.text.length < _minQueryLength)
            Container(
              color: kPrimaryLight,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, size: 14, color: kPrimary),
                  const SizedBox(width: 6),
                  Text('Results appear as you type (after 2 characters)',
                      style: sansStyle(size: 11, color: kPrimary)),
                ],
              ),
            ),

          // ── Results area ───────────────────────────────────────────────
          Expanded(
            child: switch (_state) {
              _SearchState.idle    => _idleState(),
              _SearchState.loading => _loadingState(),
              _SearchState.error   => _errorState(),
              _SearchState.done    => _results.isEmpty
                  ? _emptyState()
                  : _resultsList(provider, inLib, inWish),
            },
          ),
        ],
      ),
    );
  }

  Widget _idleState() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🔎', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 16),
            Text('Find your next read',
                style: serifStyle(size: 22, weight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text('Results appear as you type',
                style: sansStyle(size: 14, color: kInkMuted)),
          ],
        ),
      );

  Widget _loadingState() => const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: kPrimary),
            SizedBox(height: 16),
          ],
        ),
      );

  Widget _errorState() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off_outlined, size: 40, color: kInkMuted),
            const SizedBox(height: 12),
            Text('Search failed. Check connection and try again.',
                style: sansStyle(color: kInkMuted), textAlign: TextAlign.center),
          ],
        ),
      );

  Widget _emptyState() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🔎', style: TextStyle(fontSize: 40)),
            const SizedBox(height: 12),
            Text('No results for "$_lastQuery"',
                style: serifStyle(size: 18, weight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text('Try a different title or author',
                style: sansStyle(size: 13, color: kInkMuted)),
          ],
        ),
      );

  Widget _resultsList(
    LibraryProvider provider,
    bool Function(SearchResult) inLib,
    bool Function(SearchResult) inWish,
  ) =>
      ListView.separated(
        padding: const EdgeInsets.all(14),
        itemCount: _results.length + 1,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) {
          if (i == 0) {
            return Text(
              '${_results.length} results for "$_lastQuery"',
              style: sansStyle(size: 12, color: kInkMuted),
            );
          }
          final result = _results[i - 1];
          return SearchResultCard(
            result: result,
            inLibrary:       inLib(result),
            inWishlist:      inWish(result),
            onAddToLibrary:  () => _handleAdd(result, provider, true),
            onAddToWishlist: () => _handleAdd(result, provider, false),
          );
        },
      );
}
