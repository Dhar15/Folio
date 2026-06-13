import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../services/import_service.dart';
import '../constants/theme.dart';
import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'dart:typed_data';

class ImportScreen extends StatefulWidget {
  const ImportScreen({super.key});

  @override
  State<ImportScreen> createState() => _ImportScreenState();
}

enum _ImportState { idle, parsing, preview, importing, done }

class _ImportScreenState extends State<ImportScreen> {
  final _service = ImportService();

  _ImportState _state = _ImportState.idle;
  List<({String title, String author})> _parsed  = [];
  List<String>                          _skipped = [];
  int _insertedCount = 0;

  Future<void> _pickFile() async {
    setState(() => _state = _ImportState.parsing);
    try {
      final result = await _service.pickAndParse();
      if (result == null) { setState(() => _state = _ImportState.idle); return; }
      if (result.error != null) {
        _showSnack(result.error!);
        setState(() => _state = _ImportState.idle);
        return;
      }
      setState(() {
        _parsed  = result.books;
        _skipped = result.skipped;
        _state   = _ImportState.preview;
      });
    } catch (e) {
      _showSnack('Could not read file. Make sure it is a valid CSV.');
      setState(() => _state = _ImportState.idle);
    }
  }

  Future<void> _confirm() async {
    setState(() => _state = _ImportState.importing);
    final provider = context.read<LibraryProvider>();
    final count    = await provider.bulkImport(_parsed);
    setState(() { _insertedCount = count; _state = _ImportState.done; });
  }

  void _reset() => setState(() {
    _state   = _ImportState.idle;
    _parsed  = [];
    _skipped = [];
  });

  void _showSnack(String msg) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: kPrimary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: kBg,
        appBar: AppBar(
          backgroundColor: kSurface,
          surfaceTintColor: Colors.transparent,
          title: Text('Backup & Restore', style: serifStyle(size: 22, weight: FontWeight.w700)),
          actions: [
            IconButton(
              icon: const Icon(Icons.download_outlined, color: kPrimary),
              tooltip: 'Export library',
              onPressed: () async {
                final provider = context.read<LibraryProvider>();
                if (provider.library.isEmpty && provider.wishlist.isEmpty) {
                  _showSnack('Nothing to export yet');
                  return;
                }

                final csv  = provider.exportToCsvString();
                final name = 'folio_backup_${DateTime.now().millisecondsSinceEpoch}.csv';

                try {
                  await FilePicker.platform.saveFile(
                    dialogTitle: 'Save Folio backup',
                    fileName: name,
                    bytes: Uint8List.fromList(utf8.encode(csv)),
                  );
                  _showSnack('Backup saved');
                } catch (e) {
                  _showSnack('Save failed. Please try again.');
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined, color: kDanger),
              tooltip: 'Clear all books',
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: Text('Clear everything?',
                        style: serifStyle(size: 18, weight: FontWeight.w700)),
                    content: Text(
                      'This will permanently delete all books from your library and wishlist.',
                      style: sansStyle(size: 14, color: kInkMuted),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: Text('Cancel', style: sansStyle(color: kInkMuted)),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: Text('Clear all',
                            style: sansStyle(color: kDanger, weight: FontWeight.w600)),
                      ),
                    ],
                  ),
                );
                if (confirm == true && context.mounted) {
                  await context.read<LibraryProvider>().clearAll();
                  _showSnack('Library cleared');
                }
              },
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(height: 1, color: kBorder),
          ),
        ),
        body: switch (_state) {
          _ImportState.idle     => _idleView(),
          _ImportState.parsing  => _loadingView('Reading file…'),
          _ImportState.preview  => _previewView(),
          _ImportState.importing => _loadingView('Adding books to library…'),
          _ImportState.done     => _doneView(),
        },
      );

  // ── Idle ──────────────────────────────────────────────────────────────────

  Widget _idleView() => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Format guide card
          Container(
            decoration: cardDecoration(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('How to prepare your file',
                    style: serifStyle(size: 17, weight: FontWeight.w700)),
                const SizedBox(height: 12),
                Text(
                  'Create a CSV file with one book per row. '
                  'The first column is the title, the second is the author. '
                  'A header row is optional — Folio will skip it automatically.',
                  style: sansStyle(size: 13, color: kInkMuted, height: 1.6),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: kBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: kBorder),
                  ),
                  child: Text(
                    'Title,Author\n'
                    'The Alchemist,Paulo Coelho\n'
                    'Atomic Habits,James Clear\n'
                    'Sapiens,Yuval Noah Harari',
                    style: sansStyle(size: 12, color: kInk, height: 1.8).copyWith(
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '• Export from Excel or Google Sheets as .csv\n'
                  '• Or type directly in Notepad and save as .csv\n'
                  '• Author column is optional\n'
                  '• Duplicates already in your library are skipped',
                  style: sansStyle(size: 12, color: kInkMuted, height: 1.8),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: _pickFile,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: kPrimary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.upload_file_outlined, color: Colors.white),
                  const SizedBox(width: 10),
                  Text('Choose CSV File',
                      style: sansStyle(size: 15, color: Colors.white, weight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        ],
      );

  // ── Loading ───────────────────────────────────────────────────────────────

  Widget _loadingView(String label) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: kPrimary),
            const SizedBox(height: 16),
            Text(label, style: sansStyle(color: kInkMuted)),
          ],
        ),
      );

  // ── Preview ───────────────────────────────────────────────────────────────

  Widget _previewView() => Column(
        children: [
          // Summary bar
          Container(
            color: kPrimaryLight,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                const Icon(Icons.check_circle_outline, color: kPrimary, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${_parsed.length} books · tap × to remove any'
                    '${_skipped.isNotEmpty ? " · ${_skipped.length} rows skipped" : ""}',
                    style: sansStyle(size: 13, color: kPrimary, weight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),

          // Book list
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
              itemCount: _parsed.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final b = _parsed[i];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  leading: CircleAvatar(
                    backgroundColor: kPrimaryLight,
                    child: Text(
                      '${i + 1}',
                      style: sansStyle(size: 12, color: kPrimary, weight: FontWeight.w600),
                    ),
                  ),
                  title: Text(b.title,
                    style: serifStyle(size: 14, weight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                  subtitle: Text(b.author,
                    style: sansStyle(size: 12, color: kInkMuted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                  trailing: IconButton(
                    icon: const Icon(Icons.close, size: 18, color: kInkMuted),
                    onPressed: () => setState(() => _parsed.removeAt(i)),
                  ),
                );
              },
            ),
          ),

          // Action buttons
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            decoration: BoxDecoration(
              color: kSurface,
              border: Border(top: BorderSide(color: kBorder)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: _reset,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        border: Border.all(color: kBorder),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text('Cancel',
                          textAlign: TextAlign.center,
                          style: sansStyle(size: 14, weight: FontWeight.w500)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: GestureDetector(
                    onTap: _confirm,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: kPrimary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text('Add ${_parsed.length} Books to Library',
                          textAlign: TextAlign.center,
                          style: sansStyle(
                              size: 14, color: Colors.white, weight: FontWeight.w600)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );

  // ── Done ──────────────────────────────────────────────────────────────────

  Widget _doneView() => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  color: kPrimaryLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded, color: kPrimary, size: 40),
              ),
              const SizedBox(height: 20),
              Text('Import complete',
                  style: serifStyle(size: 24, weight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(
                '$_insertedCount books added to your library.',
                style: sansStyle(size: 14, color: kInkMuted),
                textAlign: TextAlign.center,
              ),
              if (_insertedCount < _parsed.length) ...[
                const SizedBox(height: 6),
                Text(
                  '${_parsed.length - _insertedCount} were already in your collection.',
                  style: sansStyle(size: 13, color: kInkMuted),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 32),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                  decoration: BoxDecoration(
                    color: kPrimary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('Go to Library',
                      style: sansStyle(
                          size: 14, color: Colors.white, weight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: _reset,
                child: Text('Import another file',
                    style: sansStyle(size: 13, color: kPrimary)),
              ),
            ],
          ),
        ),
      );
}