import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class Book {
  final String title;
  final String author;
  final double price;
  final bool isAvailable;

  Book({
    required this.title,
    required this.author,
    required this.price,
    required this.isAvailable,
  });
}

class BookAdapter extends TypeAdapter<Book> {
  @override
  final int typeId = 0;

  @override
  Book read(BinaryReader reader) {
    return Book(
      title: reader.readString(),
      author: reader.readString(),
      price: reader.readDouble(),
      isAvailable: reader.readBool(),
    );
  }

  @override
  void write(BinaryWriter writer, Book obj) {
    writer
      ..writeString(obj.title)
      ..writeString(obj.author)
      ..writeDouble(obj.price)
      ..writeBool(obj.isAvailable);
  }
}

const String kBooksBox = 'books_box';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(BookAdapter());
  await Hive.openBox<Book>(kBooksBox);
  runApp(const BooksApp());
}


const Color kBg = Color(0xFF121212);
const Color kCard = Color(0xFF1E1E1E);
const Color kAccent = Color(0xFF26A69A);
const Color kGreen = Color(0xFF4CAF50);
const Color kRed = Color(0xFFEF5350);

class BooksApp extends StatelessWidget {
  const BooksApp({super.key});

  @override
  Widget build(BuildContext context) {
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    );

    return MaterialApp(
      title: 'Books',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: kBg,
        colorScheme: const ColorScheme.dark(primary: kAccent, surface: kCard),
        appBarTheme: const AppBarTheme(
          backgroundColor: kBg,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: kAccent,
          foregroundColor: Colors.black,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: kCard,
          border: inputBorder,
          enabledBorder: inputBorder,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: kAccent, width: 1.5),
          ),
        ),
      ),
      home: const BooksScreen(),
    );
  }
}


class BooksScreen extends StatelessWidget {
  const BooksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<Book>(kBooksBox);

    return Scaffold(
      appBar: AppBar(title: const Text('My Books')),
      body: ValueListenableBuilder<Box<Book>>(
        valueListenable: box.listenable(),
        builder: (context, box, _) {
          if (box.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.menu_book_rounded, size: 72, color: Colors.white24),
                  SizedBox(height: 12),
                  Text(
                    'No books yet.\nTap + to add one.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white54, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            itemCount: box.length,
            itemBuilder: (context, index) {
              final book = box.getAt(index)!;
              return BookCard(
                book: book,
                onDelete: () {
                  box.deleteAt(index);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(content: Text('"${book.title}" deleted')),
                    );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const BooksScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class AddBookScreen {
  const new();
}

class BookCard extends StatelessWidget {
final Book book;
final VoidCallback onDelete;

const BookCard({super.key, required this.book, required this.onDelete});

@override
Widget build(BuildContext context) {
final statusColor = book.isAvailable ? kGreen : kRed;
final statusText = book.isAvailable ? 'Available' : 'Out of Stock';

return Card(
color: kCard,
margin: const EdgeInsets.symmetric(vertical: 6),
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  child: Padding(
    padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                book.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                book.author,
                style: const TextStyle(color: Colors.white60),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(
                    '\$${book.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: kAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withAlpha(38),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      statusText,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Delete',
          icon: const Icon(Icons.delete_outline, color: kRed),
          onPressed: onDelete,
        ),
      ],
    ),
  ),
);
}
}
