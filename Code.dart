import 'package:flutter/material.dart';

void main() {
  runApp(FlashcardApp());
}

class FlashcardApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: FlashcardHomePage(),
    );
  }
}

class FlashcardHomePage extends StatefulWidget {
  @override
  _FlashcardHomePageState createState() => _FlashcardHomePageState();
}

class _FlashcardHomePageState extends State<FlashcardHomePage> {
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();

  List<Map<String, String>> _flashcards = [
    {"q": "What is Flutter?", "a": "A UI toolkit by Google."},
    {"q": "What is Dart?", "a": "A programming language for Flutter."},
    {"q": "State management?", "a": "Managing UI state efficiently."},
  ];

  int learned = 0;
  bool reveal = false;

  Future<void> _refresh() async {
    await Future.delayed(Duration(seconds: 1));
    setState(() {
      learned = 0;
      _flashcards = [
        {"q": "New Q1?", "a": "New A1"},
        {"q": "New Q2?", "a": "New A2"},
        {"q": "New Q3?", "a": "New A3"},
      ];
    });
  }

  void _addCard() {
    final newCard = {"q": "Added question?", "a": "Added answer"};
    _flashcards.insert(0, newCard);
    _listKey.currentState?.insertItem(0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _addCard,
        child: Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              expandedHeight: 120,
              flexibleSpace: FlexibleSpaceBar(
                title: Text("$learned of ${_flashcards.length} learned"),
              ),
            ),
            SliverToBoxAdapter(
              child: AnimatedList(
                key: _listKey,
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                initialItemCount: _flashcards.length,
                itemBuilder: (context, index, animation) {
                  return SizeTransition(
                    sizeFactor: animation,
                    child: _buildCard(index),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(int index) {
    final card = _flashcards[index];

    return Dismissible(
      key: Key(card["q"]!),
      direction: DismissDirection.endToStart,
      onDismissed: (_) {
        setState(() {
          learned++;
          _flashcards.removeAt(index);
        });
      },
      background: Container(
        color: Colors.green,
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 20),
        child: Icon(Icons.check, color: Colors.white),
      ),
      child: Card(
        child: ListTile(
          title: Text(card["q"]!),
          subtitle: Text(card["a"]!),
          onTap: () {
            setState(() {
              reveal = !reveal;
            });
          },
        ),
      ),
    );
  }
}
