import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final box = Hive.box('flashcards');
  int currentIndex = 0;
  bool showAnswer = false;

  List get cards => box.values.toList();

  void nextCard() {
    if (currentIndex < cards.length - 1) {
      setState(() {
        currentIndex++;
        showAnswer = false;
      });
    }
  }

  void prevCard() {
    if (currentIndex > 0) {
      setState(() {
        currentIndex--;
        showAnswer = false;
      });
    }
  }

  void addCard(String q, String a) {
    box.add({'question': q, 'answer': a});
    setState(() {});
  }

  void deleteCard(int index) {
    box.deleteAt(index);
    setState(() {
      if (currentIndex > 0) currentIndex--;
      showAnswer = false;
    });
  }

  void editCard(int index, String newQ, String newA) {
    box.putAt(index, {'question': newQ, 'answer': newA});
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    var card = cards.isNotEmpty ? cards[currentIndex] : null;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text("Flashcards", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFf5f7ff), Color(0xFFe3e8ff)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: 30),
                Text(
                  cards.isNotEmpty ? "Card ${currentIndex + 1} of ${cards.length}" : "No cards yet",
                  style: TextStyle(fontSize: 16, color: Colors.indigo.shade700, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 12),

                if (cards.isEmpty) ...[
                  SizedBox(height: 40),
                  Text(
                    "No flashcards yet. Add one!",
                    style: TextStyle(fontSize: 20, color: Colors.indigo.shade700, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 24),
                ] else ...[
                  AnimatedSwitcher(
                    duration: Duration(milliseconds: 350),
                    transitionBuilder: (child, anim) => FadeTransition(opacity: anim, child: child),
                    child: Card(
                      key: ValueKey(card.hashCode),
                      elevation: 5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      margin: EdgeInsets.all(20),
                      child: Padding(
                        padding: EdgeInsets.all(25),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              showAnswer ? "Answer" : "Question",
                              style: TextStyle(fontSize: 16, color: Colors.grey),
                            ),
                            SizedBox(height: 10),
                            Text(
                              showAnswer ? card['answer'] : card['question'],
                              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 24),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: [
                    ElevatedButton.icon(
                      onPressed: cards.isNotEmpty
                          ? () {
                              setState(() {
                                showAnswer = !showAnswer;
                              });
                            }
                          : null,
                      icon: Icon(showAnswer ? Icons.visibility_off : Icons.visibility),
                      label: Text(showAnswer ? 'Hide Answer' : 'Show Answer'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo.shade600,
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: cards.isNotEmpty ? prevCard : null,
                      icon: Icon(Icons.chevron_left),
                      label: Text('Previous'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.indigo[800],
                        side: BorderSide(color: Colors.indigo.shade200),
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: cards.isNotEmpty ? nextCard : null,
                      icon: Icon(Icons.chevron_right),
                      label: Text('Next'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.indigo[800],
                        side: BorderSide(color: Colors.indigo.shade200),
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: card != null ? () => deleteCard(currentIndex) : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade400,
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text('Delete Card'),
                    ),
                    ElevatedButton(
                      onPressed: card != null
                          ? () {
                              TextEditingController q = TextEditingController(text: card['question']);
                              TextEditingController a = TextEditingController(text: card['answer']);

                              showDialog(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: Text("Edit Flashcard"),
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      TextField(controller: q),
                                      SizedBox(height: 12),
                                      TextField(controller: a),
                                    ],
                                  ),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
                                    TextButton(
                                      onPressed: () {
                                        editCard(currentIndex, q.text.trim(), a.text.trim());
                                        Navigator.pop(context);
                                      },
                                      child: Text("Update"),
                                    ),
                                  ],
                                ),
                              );
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange.shade400,
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text('Edit Card'),
                    ),
                  ],
                ),
              ],

                SizedBox(height: 16),
                Text(
                  cards.isNotEmpty ? 'Tap the + button to add more cards' : 'No cards yet; start with Add Card.',
                  style: TextStyle(fontSize: 14, color: Colors.indigo.shade600),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) {
              TextEditingController q = TextEditingController();
              TextEditingController a = TextEditingController();

              return AlertDialog(
                title: Text("Add Flashcard"),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: q, decoration: InputDecoration(labelText: "Question")),
                    SizedBox(height: 12),
                    TextField(controller: a, decoration: InputDecoration(labelText: "Answer")),
                  ],
                ),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
                  FilledButton(
                    onPressed: () {
                      if (q.text.trim().isEmpty || a.text.trim().isEmpty) return;
                      addCard(q.text.trim(), a.text.trim());
                      setState(() {
                        currentIndex = cards.length - 1;
                        showAnswer = false;
                      });
                      Navigator.pop(context);
                    },
                    child: Text("Save"),
                  ),
                ],
              );
            },
          );
        },
        icon: Icon(Icons.add),
        label: Text('Add Card'),
        backgroundColor: Colors.indigo.shade600,
      ),
    );
  }
}