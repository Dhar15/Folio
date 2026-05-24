import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../models/book.dart';
import '../constants/theme.dart';
import '../widgets/book_grid_item.dart';
import '../widgets/book_cover.dart';
import '../widgets/folio_logo.dart';
import 'detail_screen.dart';
import 'import_screen.dart';
import '../widgets/book_cover.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openBook(BuildContext context, Book book) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => DetailScreen(book: book)));

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LibraryProvider>();

    return DefaultTabController(
      length: 2,
      child: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          // ── App bar ───────────────────────────────────────────────────
          SliverAppBar(
            floating: true,
            snap: true,
            backgroundColor: kSurface,
            surfaceTintColor: Colors.transparent,
            title: const FolioLogo(size: 32),
            actions: [
              IconButton(
                icon: const Icon(Icons.search, color: kInkMuted),
                tooltip: 'Search library',
                onPressed: () => showSearch(
                  context: context,
                  delegate: _LibrarySearchDelegate(
                    library:  provider.library,
                    wishlist: provider.wishlist,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.upload_file_outlined, color: kInkMuted),
                tooltip: 'Import books',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ImportScreen()),
                ),
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(0),
              child: Container(height: 1, color: kBorder),
            ),
          ),

          // ── Hero strip ────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: _HeroStrip(provider: provider),
          ),

          // ── Recently Added (last 14 days only) ────────────────────────
          if (provider.recentlyAdded.isNotEmpty)
            SliverToBoxAdapter(
              child: _RecentlyAddedStrip(
                books: provider.recentlyAdded,
                onTap: (b) => _openBook(context, b),
              ),
            ),

          // ── Pinned tab bar ────────────────────────────────────────────
          SliverPersistentHeader(
            pinned: true,
            delegate: _StickyTabBarDelegate(
              TabBar(
                labelStyle: sansStyle(size: 13, weight: FontWeight.w600),
                unselectedLabelStyle: sansStyle(size: 13),
                labelColor: kPrimary,
                unselectedLabelColor: kInkMuted,
                indicatorColor: kPrimary,
                indicatorSize: TabBarIndicatorSize.label,
                dividerColor: kBorder,
                tabs: [
                  Tab(text: 'Library (${provider.library.length})'),
                  Tab(text: 'Wishlist (${provider.wishlist.length})'),
                ],
              ),
            ),
          ),
        ],

        // ── Tab views ─────────────────────────────────────────────────
        body: TabBarView(
          children: [
            _BookGrid(
              books: provider.library,
              emptyIcon: '📚',
              emptyTitle: 'Your shelf is empty',
              emptySubtitle: 'Search for books you have read to get started',
              onTap: (b) => _openBook(context, b),
              onMove: null,
              onRemove: (b) => provider.removeBook(b),
            ),
            _BookGrid(
              books: provider.wishlist,
              emptyIcon: '🔖',
              emptyTitle: 'Wishlist is empty',
              emptySubtitle: 'Save books you want to read later',
              onTap: (b) => _openBook(context, b),
              onMove: (b) => provider.moveToLibrary(b),
              onRemove: (b) => provider.removeBook(b),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Hero strip ────────────────────────────────────────────────────────────────

class _HeroStrip extends StatelessWidget {
  final LibraryProvider provider;
  const _HeroStrip({required this.provider});

  @override
  Widget build(BuildContext context) {
    final year = DateTime.now().year;
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [kPrimary, kPrimaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _StatItem('${provider.library.length}', 'In Library'),
          _divider(),
          _StatItem('${provider.wishlist.length}', 'Wishlist'),
          _divider(),
          _StatItem('${provider.booksReadThisYear}', 'Read $year'),
          _divider(),
          _StatItem('${provider.uniqueAuthors}', 'Authors'),
        ],
      ),
    );
  }

  Widget _divider() => Container(
        width: 1, height: 36,
        margin: const EdgeInsets.symmetric(horizontal: 10),
        color: Colors.white24,
      );
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  const _StatItem(this.value, this.label);

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: serifStyle(size: 22, weight: FontWeight.w700, color: Colors.white)),
            Text(label,
                style: sansStyle(size: 10, color: const Color(0xFF7FC47A))),
          ],
        ),
      );
}

// ── Recently added horizontal strip ──────────────────────────────────────────

class _RecentlyAddedStrip extends StatelessWidget {
  final List<Book> books;
  final void Function(Book) onTap;

  const _RecentlyAddedStrip({required this.books, required this.onTap});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Row(
              children: [
                Text('Recently Added',
                    style: serifStyle(size: 16, weight: FontWeight.w700)),
                const SizedBox(width: 6),
                Text('last 14 days',
                    style: sansStyle(size: 11, color: kInkMuted)),
              ],
            ),
          ),
          SizedBox(
            height: 138,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              itemCount: books.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                final b = books[i];
                return GestureDetector(
                  onTap: () => onTap(b),
                  child: Column(
                    children: [
                      BookCover(
                        url: b.cover,
                        title: b.title,
                        width: 72,
                        height: 106,
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        width: 72,
                        child: Text(
                          b.title,
                          style: sansStyle(size: 10, color: kInkMuted),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 4),
          Divider(color: kBorder, height: 1),
        ],
      );
}

// ── Book grid ─────────────────────────────────────────────────────────────────

class _BookGrid extends StatelessWidget {
  final List<Book> books;
  final String emptyIcon;
  final String emptyTitle;
  final String emptySubtitle;
  final void Function(Book) onTap;
  final Future<Book> Function(Book)? onMove;
  final void Function(Book) onRemove;

  const _BookGrid({
    required this.books,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.onTap,
    required this.onMove,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    if (books.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emptyIcon, style: const TextStyle(fontSize: 48)),
              const SizedBox(height: 12),
              Text(emptyTitle,
                  style: serifStyle(size: 18, weight: FontWeight.w600),
                  textAlign: TextAlign.center),
              const SizedBox(height: 6),
              Text(emptySubtitle,
                  style: sansStyle(size: 13, color: kInkMuted),
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.58,
      ),
      itemCount: books.length,
      itemBuilder: (_, i) {
        final book = books[i];
        return BookGridItem(
          book: book,
          onTap: () => onTap(book),
          onMove: onMove != null ? () => onMove!(book) : null,
          onRemove: () => onRemove(book),
        );
      },
    );
  }
}

// ── Sticky tab bar delegate ───────────────────────────────────────────────────

class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  const _StickyTabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) =>
      Container(color: kSurface, child: tabBar);

  @override
  bool shouldRebuild(_StickyTabBarDelegate old) => tabBar != old.tabBar;
}

// -- Search Books ----------------------------------------------------

class _LibrarySearchDelegate extends SearchDelegate<Book?> {
  final List<Book> library;
  final List<Book> wishlist;

  _LibrarySearchDelegate({required this.library, required this.wishlist});

  List<Book> get _all => [...library, ...wishlist];

  List<Book> _results(String q) {
    if (q.trim().isEmpty) return [];
    final lower = q.toLowerCase();
    return _all.where((b) =>
        b.title.toLowerCase().contains(lower) ||
        b.author.toLowerCase().contains(lower)).toList();
  }

  @override
  ThemeData appBarTheme(BuildContext context) => Theme.of(context).copyWith(
        appBarTheme: const AppBarTheme(backgroundColor: kSurface, elevation: 0),
        inputDecorationTheme: const InputDecorationTheme(border: InputBorder.none),
      );

  @override
  List<Widget> buildActions(BuildContext context) => [
        if (query.isNotEmpty)
          IconButton(
            icon: const Icon(Icons.clear, color: kInkMuted),
            onPressed: () => query = '',
          ),
      ];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
        icon: const Icon(Icons.arrow_back, color: kInkMuted),
        onPressed: () => close(context, null),
      );

  @override
  Widget buildSuggestions(BuildContext context) => _buildList(context);

  @override
  Widget buildResults(BuildContext context) => _buildList(context);

  Widget _buildList(BuildContext context) {
    final results = _results(query);

    if (query.trim().isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🔍', style: TextStyle(fontSize: 40)),
            const SizedBox(height: 12),
            Text('Search your library', style: serifStyle(size: 18, weight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text('By title or author', style: sansStyle(size: 13, color: kInkMuted)),
          ],
        ),
      );
    }

    if (results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('📭', style: TextStyle(fontSize: 40)),
            const SizedBox(height: 12),
            Text('No matches for "$query"',
                style: serifStyle(size: 18, weight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text('Not in your library or wishlist',
                style: sansStyle(size: 13, color: kInkMuted)),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: results.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (ctx, i) {
        final b = results[i];
        final isWishlist = b.collection == Collection.wishlist;
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          leading: BookCover(url: b.cover, title: b.title, width: 40, height: 58),
          title: Text(b.title,
              style: serifStyle(size: 14, weight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
          subtitle: Row(
            children: [
              Text(b.author,
                  style: sansStyle(size: 12, color: kInkMuted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isWishlist ? kAccentLight : kPrimaryLight,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  isWishlist ? 'Wishlist' : 'Library',
                  style: sansStyle(
                      size: 10,
                      color: isWishlist ? kAccent : kPrimary,
                      weight: FontWeight.w500),
                ),
              ),
            ],
          ),
          onTap: () {
            close(context, b);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => DetailScreen(book: b)),
            );
          },
        );
      },
    );
  }
}