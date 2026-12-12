import 'package:flutter/material.dart';

void main() => runApp(const HomophoneApp());

// ---------------------------------------------------------------------------
// DATA: 17 homophone items (5 are "challenge" items). Each option has a
// meaning, which is used to give meaning-based feedback.
// ---------------------------------------------------------------------------
class Item {
  final String sentence; // use ___ for the gap
  final Map<String, String> meanings; // word -> meaning (2 to 4 options)
  final String answer;
  final bool hard;
  const Item(this.sentence, this.meanings, this.answer, {this.hard = false});
}

const List<Item> allItems = [
  Item(
    'The children left ___ bags in the car.',
    {
      'their': 'belonging to them',
      'there': 'in or to that place',
      "they're": 'a short form of "they are"',
    },
    'their',
  ),
  Item(
    'I want to ___ a letter to my grandmother.',
    {
      'write': 'to put words on paper',
      'right': 'correct, or the opposite of left',
    },
    'write',
  ),
  Item(
    'We can ___ the sea from my window.',
    {
      'see': 'to look at something with your eyes',
      'sea': 'a large area of salt water',
    },
    'see',
  ),
  Item(
    "___ going to be late if we don't hurry.",
    {
      "You're": 'a short form of "you are"',
      'Your': 'belonging to you',
    },
    "You're",
  ),
  Item(
    'The wind ___ the leaves off the trees.',
    {
      'blew': 'the past tense of "blow" (moved air)',
      'blue': 'the colour of the sky',
    },
    'blew',
  ),
  Item(
    'I ___ the answer immediately.',
    {
      'knew': 'the past tense of "know"',
      'new': 'not old; recently made',
    },
    'knew',
  ),
  Item(
    'She has ___ brothers and sisters.',
    {
      'two': 'the number 2',
      'too': 'also, or more than needed',
      'to': 'towards; used before a verb or a place',
    },
    'two',
  ),
  Item(
    'Can you ___ the music from the garden?',
    {
      'hear': 'to notice a sound with your ears',
      'here': 'in this place',
    },
    'hear',
  ),
  Item(
    'The ___ is shining brightly today.',
    {
      'sun': 'the star that gives us light and heat',
      'son': 'a male child',
    },
    'sun',
  ),
  Item(
    'We ___ pizza for dinner last night.',
    {
      'ate': 'the past tense of "eat"',
      'eight': 'the number 8',
    },
    'ate',
  ),
  Item(
    'Would you like a ___ of cake?',
    {
      'piece': 'a part of something',
      'peace': 'calm; no war or noise',
    },
    'piece',
  ),
  Item(
    'My dog wagged its ___ when I came home.',
    {
      'tail': 'the part at the back of an animal',
      'tale': 'a story',
    },
    'tail',
  ),
  Item(
    'We need some ___ to bake the bread.',
    {
      'flour': 'the powder used to make bread and cakes',
      'flower': 'the colourful part of a plant',
    },
    'flour',
  ),
  // ---------------------------- CHALLENGE ITEMS ----------------------------
  Item(
    'The ___ of the school gave a speech to the students.',
    {
      'principal': 'the head of a school; main',
      'principle': 'a basic rule or belief',
    },
    'principal',
    hard: true,
  ),
  Item(
    'I bought some ___ paper and envelopes for my letters.',
    {
      'stationery': 'paper, pens and other writing materials',
      'stationary': 'not moving',
    },
    'stationery',
    hard: true,
  ),
  Item(
    'He gave me a nice ___ on my new jacket.',
    {
      'compliment': 'a kind or praising comment',
      'complement': 'something that completes or goes well with another thing',
    },
    'compliment',
    hard: true,
  ),
  Item(
    "I don't know ___ it will rain tomorrow.",
    {
      'whether': 'used to introduce a choice or doubt (if)',
      'weather': 'the conditions outside: rain, sun, wind',
      'wether': 'a male sheep that has been neutered',
    },
    'whether',
    hard: true,
  ),
];

// ---------------------------------------------------------------------------
// APP
// ---------------------------------------------------------------------------
class HomophoneApp extends StatelessWidget {
  const HomophoneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Homophone Challenge',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3F51B5)),
      ),
      home: const GamePage(),
    );
  }
}

enum Stage { start, quiz, result }

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  Stage stage = Stage.start;
  List<Item> deck = [];
  List<String> options = [];
  final List<Item> missed = [];
  int index = 0;
  int score = 0;
  String? selected;

  Item get current => deck[index];

  void _loadQuestion() {
    options = current.meanings.keys.toList()..shuffle();
    selected = null;
  }

  // Start and Restart both use this: new random order, score reset.
  void _start() {
    setState(() {
      deck = List.of(allItems)..shuffle();
      index = 0;
      score = 0;
      missed.clear();
      _loadQuestion();
      stage = Stage.quiz;
    });
  }

  void _choose(String word) {
    if (selected != null) return;
    setState(() {
      selected = word;
      if (word == current.answer) {
        score++;
      } else {
        missed.add(current);
      }
    });
  }

  void _next() {
    setState(() {
      if (index + 1 >= deck.length) {
        stage = Stage.result;
      } else {
        index++;
        _loadQuestion();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Homophone Challenge'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: switch (stage) {
              Stage.start => _buildStart(),
              Stage.quiz => _buildQuiz(),
              Stage.result => _buildResult(),
            },
          ),
        ),
      ),
    );
  }

  // ------------------------------ START SCREEN ------------------------------
  Widget _buildStart() {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.hearing, size: 72, color: cs.primary),
            const SizedBox(height: 16),
            Text('Homophone Challenge',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(
              'Homophones are words that sound the same but have different '
              'meanings and spellings, like "sea" and "see".\n\n'
              'Read each sentence and choose the word that fits. '
              'You will answer ${allItems.length} questions, including '
              '${allItems.where((i) => i.hard).length} challenge questions.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: _start,
              icon: const Icon(Icons.play_arrow),
              label: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Text('Start', style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------ QUIZ SCREEN -------------------------------
  Widget _buildQuiz() {
    final cs = Theme.of(context).colorScheme;
    final answered = selected != null;
    final correct = selected == current.answer;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Progress + score
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Question ${index + 1} of ${deck.length}',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              Chip(
                avatar: const Icon(Icons.star, size: 18),
                label: Text('Score: $score'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: (index + (answered ? 1 : 0)) / deck.length,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
          ),
          const SizedBox(height: 20),

          // Sentence card
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  if (current.hard)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.deepOrange.shade100,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text('🔥 Challenge question',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  _sentence(cs),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Options
          for (final w in options) ...[
            _optionButton(w),
            const SizedBox(height: 10),
          ],

          // Feedback
          if (answered) ...[
            const SizedBox(height: 6),
            _feedback(correct),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: _next,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  index + 1 >= deck.length ? 'See results' : 'Next question',
                  style: const TextStyle(fontSize: 17),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _sentence(ColorScheme cs) {
    final parts = current.sentence.split('___');
    final answered = selected != null;
    final correct = selected == current.answer;
    const base = TextStyle(fontSize: 22, height: 1.5, color: Colors.black87);

    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(style: base, children: [
        TextSpan(text: parts[0]),
        TextSpan(
          text: answered ? current.answer : ' _______ ',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: answered ? Colors.green.shade700 : cs.primary,
          ),
        ),
        TextSpan(text: parts.length > 1 ? parts[1] : ''),
      ]),
      key: ValueKey('$index-$answered-$correct'),
    );
  }

  Widget _optionButton(String word) {
    Color? bg;
    Color fg = Colors.black87;
    IconData? icon;

    if (selected != null) {
      if (word == current.answer) {
        bg = Colors.green.shade100;
        fg = Colors.green.shade900;
        icon = Icons.check_circle;
      } else if (word == selected) {
        bg = Colors.red.shade100;
        fg = Colors.red.shade900;
        icon = Icons.cancel;
      } else {
        bg = Colors.grey.shade200;
        fg = Colors.grey.shade600;
      }
    }

    return OutlinedButton(
      onPressed: selected == null ? () => _choose(word) : null,
      style: OutlinedButton.styleFrom(
        backgroundColor: bg,
        disabledBackgroundColor: bg,
        foregroundColor: fg,
        disabledForegroundColor: fg,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        side: BorderSide(color: fg.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(word, style: const TextStyle(fontSize: 19)),
          if (icon != null) ...[
            const SizedBox(width: 8),
            Icon(icon, size: 22),
          ],
        ],
      ),
    );
  }

  Widget _feedback(bool correct) {
    final a = current.answer;
    final am = current.meanings[a]!;
    final color = correct ? Colors.green : Colors.red;

    String text;
    if (correct) {
      text = 'Correct! "$a" means: $am.';
    } else {
      final s = selected!;
      text = 'Not quite. "$s" means: ${current.meanings[s]}.\n\n'
          'In this sentence you need "$a", which means: $am.';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.shade50,
        border: Border.all(color: color.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(text, style: const TextStyle(fontSize: 16, height: 1.4)),
    );
  }

  // ----------------------------- RESULT SCREEN ------------------------------
  Widget _buildResult() {
    final pct = (score / deck.length * 100).round();
    final msg = pct >= 90
        ? 'Excellent work! 🏆'
        : pct >= 70
            ? 'Great job! 👏'
            : pct >= 50
                ? 'Good effort. Keep practising! 💪'
                : 'Keep going: practice makes perfect! 📚';

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Your result',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 12),
          Text('$score / ${deck.length}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 52, fontWeight: FontWeight.bold)),
          Text('$pct%  ·  $msg',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 20),
          if (missed.isNotEmpty) ...[
            const Text('Words to review:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            for (final m in missed)
              Card(
                child: ListTile(
                  title: Text(m.sentence.replaceAll('___', m.answer)),
                  subtitle: Text('"${m.answer}" means: ${m.meanings[m.answer]}'),
                ),
              ),
          ] else
            const Text('No mistakes: perfect score! 🎉',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 18)),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _start,
            icon: const Icon(Icons.refresh),
            label: const Padding(
              padding: EdgeInsets.all(12),
              child: Text('Restart', style: TextStyle(fontSize: 18)),
            ),
          ),
        ],
      ),
    );
  }
}
