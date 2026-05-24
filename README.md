# Folio 📖
> A personal book library app for Android — track what you've read, discover what to read next.

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart)
![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android)
![License](https://img.shields.io/badge/License-MIT-green)

---

## Screenshots

| Library | Search | Stats | Import |
|---|---|---|---|
| ![Library](assets/screenshots/main.png) | ![Search](assets/screenshots/search.png) | ![Stats](assets/screenshots/stats.png) | ![Import](assets/screenshots/import.png) |

---

## Features

- **Personal Library** — track books you have read with ratings, notes, and reading dates
- **Wishlist** — save books you want to read later
- **Smart Search** — live search across Open Library and Google Books as you type (debounced, no button needed)
- **Bulk Import** — import your entire reading history from a CSV file instantly
- **Background Enrichment** — covers and metadata fetch automatically after import with a live progress banner
- **Library Search** — instantly find any book in your collection by title or author
- **Reading Stats** — track books read, unique authors, favourite genres, and monthly activity
- **Notes & Quotes** — add timestamped personal notes and save favourite quotes per book
- **Cover Picker** — manually correct a wrong cover by picking from search results

---

## Tech Stack

| Layer | Choice |
|---|---|
| Framework | Flutter 3.x |
| Language | Dart 3.x |
| Local DB | SQLite via `sqflite` |
| State Management | Provider |
| Book APIs | Open Library + Google Books (free, no key) |
| Image Caching | `cached_network_image` |
| Fonts | Playfair Display + DM Sans via `google_fonts` |
| File Import | `file_picker` + `csv` |

---

## Project Structure

```
lib/
├── main.dart                         # Entry point
├── app.dart                          # MaterialApp + bottom nav shell
├── models/
│   ├── book.dart                     # Book model + SQLite serialization
│   ├── note.dart                     # Note model
│   └── search_result.dart            # API search result model
├── constants/
│   └── theme.dart                    # Palette, text styles, card decoration
├── services/
│   ├── database_service.dart         # SQLite CRUD
│   ├── import_service.dart           # CSV parsing
│   └── api/
│       ├── open_library_service.dart # Open Library API
│       ├── google_books_service.dart # Google Books API
│       └── book_search_service.dart  # Parallel search + merge strategy
├── providers/
│   └── library_provider.dart         # All state, mutations, enrichment queue
├── screens/
│   ├── home_screen.dart              # Library + Wishlist tabs, recently added
│   ├── search_screen.dart            # Live book search
│   ├── detail_screen.dart            # Book detail + personal fields
│   ├── stats_screen.dart             # Reading statistics
│   └── import_screen.dart            # CSV import flow
└── widgets/
    ├── book_cover.dart               # Network image with initials fallback
    ├── book_card.dart                # Full-width list card
    ├── book_grid_item.dart           # 2-column grid tile
    ├── search_result_card.dart       # Search result row
    ├── star_rating.dart              # Interactive / read-only star rating
    ├── folio_logo.dart               # Custom painted logo
    └── enrichment_banner.dart        # Background fetch progress banner
```

---

## Getting Started

### Prerequisites

- Flutter SDK `>=3.0.0` — [install guide](https://docs.flutter.dev/get-started/install)
- Android device or emulator (API 21+)
- USB debugging enabled on device

### Run locally

```bash
# Clone the repo
git clone https://github.com/<your-username>/folio.git
cd folio

# Install dependencies
flutter pub get

# Run on connected device
flutter run
```

### Build release APK

```bash
flutter build apk --release
```

APK output: `build/app/outputs/flutter-apk/app-release.apk`

---

## Book Import via CSV

Folio supports bulk import from a `.csv` file. Format:

```
Title,Author
The Alchemist,Paulo Coelho
Atomic Habits,James Clear
Sapiens,Yuval Noah Harari
```

- Header row is optional — Folio detects and skips it automatically
- Author column is optional
- Duplicates already in your library are silently skipped
- After import, covers and metadata are fetched in the background in batches of 3

To export from **Google Sheets**: File → Download → CSV  
To export from **Excel**: File → Save As → CSV UTF-8

---

## API Usage

Folio uses two free public APIs with no authentication required:

| API | Used for |
|---|---|
| [Open Library](https://openlibrary.org/developers/api) | Primary search, ISBNs, subject tags, page counts |
| [Google Books](https://developers.google.com/books) | Descriptions, cover images, categories |

Search fires both APIs in parallel. Open Library results are primary; Google Books fills in missing fields. Results are merged by title/ISBN match.

---

## Roadmap

- [ ] Barcode scanner (ISBN scan via camera)
- [ ] Reading goal with progress ring on Stats screen
- [ ] Sort and filter in library grid (by title, author, rating, date)
- [ ] Export library to CSV
- [ ] Cloud sync via Supabase

---
