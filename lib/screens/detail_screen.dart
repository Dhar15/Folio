import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/book.dart';
import '../models/note.dart';
import '../providers/library_provider.dart';
import '../constants/theme.dart';
import '../widgets/book_cover.dart';
import '../widgets/star_rating.dart';
import '../services/api/book_search_service.dart';
import '../models/search_result.dart';
import '../widgets/book_cover.dart';

class DetailScreen extends StatefulWidget {
  final Book book;
  const DetailScreen({super.key, required this.book});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late Book _book;
  final _uuid         = const Uuid();
  final _noteCtrl     = TextEditingController();
  final _quoteCtrl    = TextEditingController();
  final _startCtrl    = TextEditingController();
  final _finishCtrl   = TextEditingController();

  @override
  void initState() {
    super.initState();
    _book = widget.book;
    _startCtrl.text  = _book.startDate  ?? '';
    _finishCtrl.text = _book.finishDate ?? '';
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    _quoteCtrl.dispose();
    _startCtrl.dispose();
    _finishCtrl.dispose();
    super.dispose();
  }

  Future<void> _save(Book updated) async {
    setState(() => _book = updated);
    await context.read<LibraryProvider>().updateBook(updated);
  }

  Future<void> _pickDate(TextEditingController ctrl, String field) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: kPrimary),
        ),
        child: child!,
      ),
    );
    if (picked == null) return;
    final formatted = '${picked.year}-${picked.month.toString().padLeft(2,'0')}-${picked.day.toString().padLeft(2,'0')}';
    ctrl.text = formatted;
    await _save(field == 'start'
        ? _book.copyWith(startDate: formatted)
        : _book.copyWith(finishDate: formatted));
  }

  void _addNote() {
    if (_noteCtrl.text.trim().isEmpty) return;
    final note = Note(id: _uuid.v4(), text: _noteCtrl.text.trim(), timestamp: DateTime.now());
    _noteCtrl.clear();
    _save(_book.copyWith(notes: [..._book.notes, note]));
  }

  void _deleteNote(String id) =>
      _save(_book.copyWith(notes: _book.notes.where((n) => n.id != id).toList()));

  void _addQuote() {
    if (_quoteCtrl.text.trim().isEmpty) return;
    _save(_book.copyWith(quotes: [..._book.quotes, _quoteCtrl.text.trim()]));
    _quoteCtrl.clear();
  }

  void _deleteQuote(int index) =>
      _save(_book.copyWith(
          quotes: [..._book.quotes]..removeAt(index)));

  Future<void> _refreshCover() async {
    _showSnack('Searching for cover…');
    try {
      final results = await BookSearchService().search('${_book.title} ${_book.author}');
      if (results.isEmpty || !mounted) { _showSnack('No results found'); return; }

      // Show a picker so user can choose the right match
      final picked = await showModalBottomSheet<SearchResult>(
        context: context,
        backgroundColor: kSurface,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        builder: (_) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          maxChildSize: 0.9,
          builder: (_, ctrl) => Column(
            children: [
              const SizedBox(height: 8),
              Container(width: 36, height: 4,
                  decoration: BoxDecoration(color: kBorder, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text('Pick the correct match',
                    style: serifStyle(size: 17, weight: FontWeight.w700)),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text('Tap the correct book to use its cover and metadata',
                    style: sansStyle(size: 12, color: kInkMuted)),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  controller: ctrl,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: results.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (ctx, i) {
                    final r = results[i];
                    return GestureDetector(
                      onTap: () => Navigator.pop(ctx, r),
                      child: Container(
                        decoration: cardDecoration(),
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            BookCover(url: r.cover, title: r.title, width: 48, height: 70),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(r.title,
                                      style: serifStyle(size: 13, weight: FontWeight.w600),
                                      maxLines: 2, overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 3),
                                  Text(r.author,
                                      style: sansStyle(size: 11, color: kInkMuted)),
                                  if (r.year.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(r.year,
                                        style: sansStyle(size: 11, color: kInkMuted)),
                                  ],
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right, color: kInkMuted),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );

      if (picked == null || !mounted) return;

      final enriched = _book.copyWith(
        cover:       picked.cover.isNotEmpty       ? picked.cover       : _book.cover,
        description: picked.description.isNotEmpty ? picked.description : _book.description,
        genres:      picked.genres.isNotEmpty      ? picked.genres      : _book.genres,
        year:        picked.year.isNotEmpty        ? picked.year        : _book.year,
        pages:       picked.pages > 0              ? picked.pages       : _book.pages,
        isbn:        picked.isbn.isNotEmpty        ? picked.isbn        : _book.isbn,
        olKey:       picked.olKey.isNotEmpty       ? picked.olKey       : _book.olKey,
        gbId:        picked.gbId.isNotEmpty        ? picked.gbId        : _book.gbId,
      );

      await context.read<LibraryProvider>().updateBook(enriched);
      if (mounted) setState(() => _book = enriched);
      _showSnack('Cover updated');
    } catch (_) {
      _showSnack('Failed to fetch. Try again.');
    }
  }

  void _showSnack(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(msg),
        backgroundColor: kPrimary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));

  // ── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kSurface,
        title: Text(_book.title,
            style: serifStyle(size: 16, weight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: kDanger),
            onPressed: _confirmRemove,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _bookHeader(),
          const SizedBox(height: 14),
          if (_book.description.isNotEmpty) _descriptionCard(),
          _readingDatesCard(),
          _notesCard(),
          _quotesCard(),
        ],
      ),
    );
  }

  // ── Sections ─────────────────────────────────────────────────────────────

  Widget _bookHeader() => Container(
        decoration: cardDecoration(),
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                BookCover(url: _book.cover, title: _book.title, width: 120, height: 176),
                Positioned(
                  bottom: 4,
                  right: 4,
                  child: GestureDetector(
                    onTap: _refreshCover,
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(Icons.refresh, size: 14, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _book.collection == Collection.wishlist ? '♡ WISHLIST' : '📚 LIBRARY',
                    style: sansStyle(size: 9, weight: FontWeight.w600,
                        color: _book.collection == Collection.wishlist ? kAccent : kPrimary),
                  ),
                  const SizedBox(height: 6),
                  Text(_book.title, style: serifStyle(size: 18, weight: FontWeight.w700), maxLines: 3),
                  const SizedBox(height: 4),
                  Text('by ${_book.author}', style: sansStyle(size: 13, color: kInkMuted)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    children: [
                      if (_book.year.isNotEmpty) _meta('📅 ${_book.year}'),
                      if (_book.pages > 0)       _meta('📄 ${_book.pages}p'),
                    ],
                  ),
                  if (_book.genres.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: _book.genres.take(4).map(_genreChip).toList(),
                    ),
                  ],
                  const SizedBox(height: 12),
                  StarRating(
                    value: _book.rating,
                    size: 22,
                    onChanged: (r) => _save(_book.copyWith(rating: r == _book.rating ? 0 : r)),
                  ),
                  if (_book.collection == Collection.wishlist) ...[
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () async {
                        final moved = await context.read<LibraryProvider>().moveToLibrary(_book);
                        setState(() => _book = moved);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: kPrimary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text('Move to Library',
                            style: sansStyle(size: 12, color: Colors.white, weight: FontWeight.w500)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );

  Widget _descriptionCard() => _card(
        'ABOUT THIS BOOK',
        Text(_book.description, style: sansStyle(size: 13, color: kInkMuted, height: 1.7)),
      );

  Widget _readingDatesCard() => _card(
        'READING DATES',
        Row(
          children: [
            Expanded(child: _dateField('Started', _startCtrl, 'start')),
            const SizedBox(width: 12),
            Expanded(child: _dateField('Finished', _finishCtrl, 'finish')),
          ],
        ),
      );

  Widget _notesCard() => _card(
        'MY NOTES',
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _noteCtrl,
                    style: sansStyle(size: 13),
                    maxLines: 2,
                    decoration: const InputDecoration(hintText: 'Write a note…'),
                  ),
                ),
                const SizedBox(width: 8),
                _greenBtn('Add', _addNote),
              ],
            ),
            const SizedBox(height: 12),
            if (_book.notes.isEmpty)
              Text('No notes yet', style: sansStyle(size: 13, color: kInkMuted))
            else
              ..._book.notes.map((n) => _noteItem(n)),
          ],
        ),
      );

  Widget _quotesCard() => _card(
        'FAVOURITE QUOTES',
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _quoteCtrl,
                    style: sansStyle(size: 13),
                    maxLines: 2,
                    decoration: const InputDecoration(hintText: 'A passage worth remembering…'),
                  ),
                ),
                const SizedBox(width: 8),
                _greenBtn('Save', _addQuote),
              ],
            ),
            const SizedBox(height: 12),
            ..._book.quotes.asMap().entries.map((e) => _quoteItem(e.key, e.value)),
          ],
        ),
      );

  // ── Helpers ───────────────────────────────────────────────────────────────

  Widget _card(String title, Widget child) => Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: cardDecoration(),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: sansStyle(size: 10, weight: FontWeight.w600, color: kInkMuted)
                    .copyWith(letterSpacing: 1.5)),
            const SizedBox(height: 14),
            child,
          ],
        ),
      );

  Widget _dateField(String label, TextEditingController ctrl, String field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: sansStyle(size: 12, color: kInkMuted)),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: () => _pickDate(ctrl, field),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                border: Border.all(color: kBorder),
                borderRadius: BorderRadius.circular(8),
                color: kSurface,
              ),
              child: Text(
                ctrl.text.isEmpty ? 'Select date' : ctrl.text,
                style: sansStyle(size: 13, color: ctrl.text.isEmpty ? kInkMuted : kInk),
              ),
            ),
          ),
        ],
      );

  Widget _noteItem(Note note) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: kBg,
          borderRadius: BorderRadius.circular(8),
          border: Border(left: BorderSide(color: kPrimary, width: 3)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_fmtDate(note.timestamp), style: sansStyle(size: 11, color: kInkMuted)),
                  const SizedBox(height: 4),
                  Text(note.text, style: sansStyle(size: 13, height: 1.6)),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => _deleteNote(note.id),
              child: const Icon(Icons.close, size: 16, color: kInkMuted),
            ),
          ],
        ),
      );

  Widget _quoteItem(int index, String quote) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: kAccentLight,
          borderRadius: const BorderRadius.only(
            topRight: Radius.circular(8),
            bottomRight: Radius.circular(8),
          ),
          border: Border(left: BorderSide(color: kAccent, width: 3)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text('"$quote"',
                  style: serifStyle(size: 13, color: kInk).copyWith(fontStyle: FontStyle.italic)),
            ),
            GestureDetector(
              onTap: () => _deleteQuote(index),
              child: const Icon(Icons.close, size: 16, color: kInkMuted),
            ),
          ],
        ),
      );

  Widget _meta(String text) => Text(text, style: sansStyle(size: 12, color: kInkMuted));

  Widget _genreChip(String g) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: kPrimaryLight, borderRadius: BorderRadius.circular(20)),
        child: Text(g, style: sansStyle(size: 10, color: kPrimary, weight: FontWeight.w500)),
      );

  Widget _greenBtn(String label, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(color: kPrimary, borderRadius: BorderRadius.circular(8)),
          child: Text(label, style: sansStyle(size: 13, color: Colors.white, weight: FontWeight.w500)),
        ),
      );

  String _fmtDate(DateTime d) =>
      '${d.day} ${['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][d.month-1]} ${d.year}';

  Future<void> _confirmRemove() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Remove book?', style: serifStyle(size: 18, weight: FontWeight.w700)),
        content: Text('This will remove "${_book.title}" from your collection.',
            style: sansStyle(size: 14, color: kInkMuted)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: Text('Cancel', style: sansStyle(color: kInkMuted))),
          TextButton(onPressed: () => Navigator.pop(context, true),
              child: Text('Remove', style: sansStyle(color: kDanger, weight: FontWeight.w600))),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<LibraryProvider>().removeBook(_book);
      if (mounted) Navigator.pop(context);
    }
  }
}
