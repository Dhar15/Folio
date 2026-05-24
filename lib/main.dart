import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/library_provider.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final libraryProvider = LibraryProvider();
  await libraryProvider.init();

  runApp(
    ChangeNotifierProvider.value(
      value: libraryProvider,
      child: const FolioApp(),
    ),
  );
}
