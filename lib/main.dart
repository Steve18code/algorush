// AlgoRush — Random Coding Challenge Generator
// Single-file Flutter app (main.dart)
//
// ✨ Features
// - Generate random coding challenges from a curated bank
// - Filter by difficulty and preferred language
// - Daily Challenge (persists per calendar day)
// - Mark Done → builds a simple streak counter
// - Save to Favorites, copy/share challenge
// - Light/indigo branding to match the AlgoRush visuals
//
// 📦 Add these to your pubspec.yaml (latest compatible versions):
// dependencies:
//   flutter:
//     sdk: flutter
//   shared_preferences: ^2.2.3
//   share_plus: ^10.0.2
//
// Run: flutter pub get
//      flutter run

import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AlgoRushApp());
}

class AlgoRushApp extends StatelessWidget {
  const AlgoRushApp({super.key});

  @override
  Widget build(BuildContext context) {
    final base = ThemeData(
      colorSchemeSeed: const Color(0xFF244F84),
      useMaterial3: true,
    );
    return MaterialApp(
      title: 'AlgoRush',
      debugShowCheckedModeBanner: false,
      theme: base.copyWith(
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          titleTextStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
        ),
        chipTheme: base.chipTheme.copyWith(
          labelStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

enum Difficulty { easy, medium, hard }

extension DifficultyX on Difficulty {
  String get label => switch (this) {
    Difficulty.easy => 'Easy',
    Difficulty.medium => 'Medium',
    Difficulty.hard => 'Hard',
  };
}

class Challenge {
  final String id; // stable id for persistence
  final String title;
  final String description;
  final Difficulty difficulty;
  final List<String> languages; // suggested languages
  final List<String> tags;

  const Challenge({
    required this.id,
    required this.title,
    required this.description,
    required this.difficulty,
    this.languages = const ['Any'],
    this.tags = const [],
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'description': description,
    'difficulty': difficulty.index,
    'languages': languages,
    'tags': tags,
  };

  factory Challenge.fromMap(Map<String, dynamic> m) => Challenge(
    id: m['id'],
    title: m['title'],
    description: m['description'],
    difficulty: Difficulty.values[m['difficulty'] ?? 0],
    languages: (m['languages'] as List).cast<String>(),
    tags: (m['tags'] as List).cast<String>(),
  );

  String prettyText() {
    return '# ${title}\n\nDifficulty: ${difficulty.label}\nLanguages: ${languages.join(', ')}\nTags: ${tags.join(', ')}\n\n${description}';
  }
}

// --- Sample challenge bank (add/modify as you like) ---
final List<Challenge> kChallengeBank = [
  Challenge(
    id: 'rev-string',
    title: 'Reverse a String',
    description:
        'Given a string s, return it reversed without using built-in reverse helpers.',
    difficulty: Difficulty.easy,
    languages: ['Any'],
    tags: ['strings', 'fundamentals'],
  ),
  Challenge(
    id: 'is-anagram',
    title: 'Valid Anagram',
    description:
        'Given two strings, determine if one is an anagram of the other. Ignore case and spaces.',
    difficulty: Difficulty.easy,
    languages: ['Any'],
    tags: ['hashing', 'strings'],
  ),
  Challenge(
    id: 'two-sum',
    title: 'Two Sum',
    description:
        'Return indices of the two numbers such that they add up to a target.',
    difficulty: Difficulty.easy,
    languages: ['Any'],
    tags: ['arrays', 'hashmap'],
  ),
  Challenge(
    id: 'palindrome',
    title: 'Palindrome Check',
    description:
        'Check if a string is a palindrome considering only alphanumeric characters and ignoring case.',
    difficulty: Difficulty.easy,
    languages: ['Any'],
    tags: ['strings', 'two-pointers'],
  ),
  Challenge(
    id: 'fizzbuzz',
    title: 'FizzBuzz',
    description:
        'Print numbers from 1..n. Multiples of 3 → Fizz, 5 → Buzz, both → FizzBuzz.',
    difficulty: Difficulty.easy,
    languages: ['Any'],
    tags: ['loops'],
  ),
  Challenge(
    id: 'valid-parens',
    title: 'Valid Parentheses',
    description:
        'Given a string with (){}[], determine if the brackets are balanced.',
    difficulty: Difficulty.medium,
    languages: ['Any'],
    tags: ['stack'],
  ),
  Challenge(
    id: 'merge-intervals',
    title: 'Merge Intervals',
    description: 'Given a list of intervals, merge all overlapping intervals.',
    difficulty: Difficulty.medium,
    languages: ['Any'],
    tags: ['sorting', 'intervals'],
  ),
  Challenge(
    id: 'binary-search',
    title: 'Binary Search',
    description:
        'Implement binary search to find a target in a sorted array. Return index or -1.',
    difficulty: Difficulty.easy,
    languages: ['Any'],
    tags: ['arrays', 'search'],
  ),
  Challenge(
    id: 'max-subarray',
    title: 'Maximum Subarray (Kadane)',
    description:
        'Find the contiguous subarray with the largest sum and return that sum.',
    difficulty: Difficulty.medium,
    languages: ['Any'],
    tags: ['dynamic-programming'],
  ),
  Challenge(
    id: 'group-anagrams',
    title: 'Group Anagrams',
    description:
        'Group a list of strings such that anagrams appear in the same sublist.',
    difficulty: Difficulty.medium,
    languages: ['Any'],
    tags: ['hashmap', 'strings'],
  ),
  Challenge(
    id: 'rot-matrix',
    title: 'Rotate Matrix',
    description: 'Rotate an n×n matrix by 90° in-place.',
    difficulty: Difficulty.hard,
    languages: ['Any'],
    tags: ['matrix', 'in-place'],
  ),
  Challenge(
    id: 'word-ladder',
    title: 'Word Ladder',
    description:
        'Shortest transformation from beginWord to endWord given a dictionary; one letter at a time.',
    difficulty: Difficulty.hard,
    languages: ['Any'],
    tags: ['graphs', 'bfs'],
  ),
  Challenge(
    id: 'lru-cache',
    title: 'LRU Cache',
    description:
        'Design a data structure that supports get/put in O(1) using an LRU eviction policy.',
    difficulty: Difficulty.hard,
    languages: ['Any'],
    tags: ['design', 'linked-list', 'hashmap'],
  ),
  Challenge(
    id: 'valid-bst',
    title: 'Validate BST',
    description:
        'Given a binary tree, check if it is a valid Binary Search Tree.',
    difficulty: Difficulty.medium,
    languages: ['Any'],
    tags: ['trees', 'dfs'],
  ),
  Challenge(
    id: 'climb-stairs',
    title: 'Climbing Stairs',
    description:
        'You can climb 1 or 2 steps. In how many distinct ways can you climb to the top?',
    difficulty: Difficulty.easy,
    languages: ['Any'],
    tags: ['dynamic-programming'],
  ),
  Challenge(
    id: 'min-stack',
    title: 'Min Stack',
    description:
        'Design a stack that supports push, pop, top, and retrieving the minimum in O(1).',
    difficulty: Difficulty.medium,
    languages: ['Any'],
    tags: ['stack', 'design'],
  ),
  Challenge(
    id: 'longest-substring',
    title: 'Longest Substring Without Repeating',
    description:
        'Given a string s, find the length of the longest substring without repeating characters.',
    difficulty: Difficulty.medium,
    languages: ['Any'],
    tags: ['sliding-window'],
  ),
  Challenge(
    id: 'island-count',
    title: 'Number of Islands',
    description:
        'Given a 2D grid of 1s and 0s, count the number of islands (connected 1s).',
    difficulty: Difficulty.medium,
    languages: ['Any'],
    tags: ['dfs', 'bfs', 'grid'],
  ),
  Challenge(
    id: 'top-k',
    title: 'Top K Frequent Elements',
    description: 'Return the k most frequent elements in an array.',
    difficulty: Difficulty.medium,
    languages: ['Any'],
    tags: ['heap', 'hashmap'],
  ),
  Challenge(
    id: 'coin-change',
    title: 'Coin Change',
    description:
        'Given coins and an amount, compute fewest coins to make up that amount; -1 if impossible.',
    difficulty: Difficulty.hard,
    languages: ['Any'],
    tags: ['dynamic-programming'],
  ),
  Challenge(
    id: 'edit-distance',
    title: 'Edit Distance',
    description: 'Compute the Levenshtein distance between two strings.',
    difficulty: Difficulty.hard,
    languages: ['Any'],
    tags: ['dynamic-programming', 'strings'],
  ),
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _random = Random();

  Challenge? current;
  Difficulty? filterDifficulty; // null = Any
  String? filterLanguage; // null = Any
  bool avoidRepeats = true;

  List<String> historyIds = [];
  List<String> favoriteIds = [];
  Challenge? dailyChallenge;
  int streak = 0;
  DateTime? lastCompletedDate;

  static const _kFavoritesKey = 'favorites';
  static const _kHistoryKey = 'history';
  static const _kDailyKey =
      'daily'; // json with {date: yyyy-mm-dd, challenge: {...}}
  static const _kStreakKey = 'streak';
  static const _kLastDoneKey = 'lastDoneDate';

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();

    favoriteIds = (prefs.getStringList(_kFavoritesKey) ?? []).toList();
    historyIds = (prefs.getStringList(_kHistoryKey) ?? []).toList();

    // daily
    final dailyRaw = prefs.getString(_kDailyKey);
    if (dailyRaw != null) {
      final m = jsonDecode(dailyRaw) as Map<String, dynamic>;
      final dateStr = m['date'] as String?;
      if (dateStr == _dateKey(DateTime.now())) {
        dailyChallenge = Challenge.fromMap(m['challenge']);
      }
    }

    streak = prefs.getInt(_kStreakKey) ?? 0;
    final last = prefs.getString(_kLastDoneKey);
    if (last != null) lastCompletedDate = DateTime.tryParse(last);

    // ensure a daily challenge exists
    dailyChallenge ??= _pickRandom();
    await _saveDaily(dailyChallenge!);

    setState(() {});
  }

  Future<void> _saveDaily(Challenge c) async {
    final prefs = await SharedPreferences.getInstance();
    final m = {'date': _dateKey(DateTime.now()), 'challenge': c.toMap()};
    await prefs.setString(_kDailyKey, jsonEncode(m));
  }

  String _dateKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Challenge? _applyFilters(List<Challenge> list) {
    final filtered = list.where((c) {
      final okDiff =
          filterDifficulty == null || c.difficulty == filterDifficulty;
      final okLang =
          filterLanguage == null ||
          c.languages.contains(filterLanguage) ||
          c.languages.contains('Any');
      final okRepeat = !avoidRepeats || !historyIds.contains(c.id);
      return okDiff && okLang && okRepeat;
    }).toList();
    if (filtered.isEmpty) return null;
    return filtered[_random.nextInt(filtered.length)];
  }

  Challenge _pickRandom() {
    final c =
        _applyFilters(kChallengeBank) ??
        kChallengeBank[_random.nextInt(kChallengeBank.length)];
    return c;
  }

  Future<void> _generateNew() async {
    final c = _pickRandom();
    setState(() => current = c);
    await _pushHistory(c.id);
  }

  Future<void> _pushHistory(String id) async {
    final prefs = await SharedPreferences.getInstance();
    historyIds.add(id);
    // keep only last 100
    if (historyIds.length > 100) {
      historyIds = historyIds.sublist(historyIds.length - 100);
    }
    await prefs.setStringList(_kHistoryKey, historyIds);
  }

  Future<void> _toggleFavorite(Challenge c) async {
    final prefs = await SharedPreferences.getInstance();
    if (favoriteIds.contains(c.id)) {
      favoriteIds.remove(c.id);
    } else {
      favoriteIds.add(c.id);
    }
    await prefs.setStringList(_kFavoritesKey, favoriteIds);
    setState(() {});
  }

  Future<void> _markDone(Challenge c) async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now();
    if (lastCompletedDate == null) {
      streak = 1;
    } else {
      final last = DateTime(
        lastCompletedDate!.year,
        lastCompletedDate!.month,
        lastCompletedDate!.day,
      );
      final now = DateTime(today.year, today.month, today.day);
      final diff = now.difference(last).inDays;
      if (diff == 0) {
        // already completed today → no change
      } else if (diff == 1) {
        streak += 1;
      } else {
        streak = 1; // reset
      }
    }
    lastCompletedDate = today;
    await prefs.setInt(_kStreakKey, streak);
    await prefs.setString(_kLastDoneKey, today.toIso8601String());
    if (current == null) {
      await _generateNew();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AlgoRush'),
        actions: [
          IconButton(
            tooltip: 'Favorites',
            icon: const Icon(Icons.favorite),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => FavoritesScreen(favoriteIds: favoriteIds),
              ),
            ),
          ),
          IconButton(
            tooltip: 'History',
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => HistoryScreen(historyIds: historyIds),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _DailyCard(
            challenge: dailyChallenge,
            onRefresh: () async {
              dailyChallenge = _pickRandom();
              await _saveDaily(dailyChallenge!);
              setState(() {});
            },
          ),
          const SizedBox(height: 16),
          _Filters(
            difficulty: filterDifficulty,
            language: filterLanguage,
            avoidRepeats: avoidRepeats,
            onChanged: (d, l, a) => setState(() {
              filterDifficulty = d;
              filterLanguage = l;
              avoidRepeats = a;
            }),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _generateNew,
                  icon: const Icon(Icons.bolt),
                  label: const Text('Generate Challenge'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (current != null)
            _ChallengeCard(
              challenge: current!,
              isFavorite: favoriteIds.contains(current!.id),
              onFavorite: () => _toggleFavorite(current!),
              onShare: () =>
                  Share.share(current!.prettyText(), subject: current!.title),
              onCopy: () => _copy(context, current!.prettyText()),
              onDone: () => _markDone(current!),
              streak: streak,
            )
          else
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Center(
                child: Text('Tap "Generate Challenge" to get started!'),
              ),
            ),
        ],
      ),
    );
  }

  void _copy(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Copied to clipboard')));
  }
}

class _DailyCard extends StatelessWidget {
  final Challenge? challenge;
  final VoidCallback onRefresh;
  const _DailyCard({required this.challenge, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scheme.primaryContainer, scheme.secondaryContainer],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.star_rate_rounded, size: 36),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Daily Challenge',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    challenge == null ? '—' : challenge!.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    challenge?.description ?? '',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            IconButton(onPressed: onRefresh, icon: const Icon(Icons.refresh)),
          ],
        ),
      ),
    );
  }
}

class _Filters extends StatelessWidget {
  final Difficulty? difficulty;
  final String? language;
  final bool avoidRepeats;
  final void Function(Difficulty?, String?, bool) onChanged;

  const _Filters({
    required this.difficulty,
    required this.language,
    required this.avoidRepeats,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final langs = <String>[
      'Any',
      'Python',
      'JavaScript',
      'Java',
      'Dart',
      'C++',
    ];

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        // Difficulty
        _Pill(
          child: DropdownButton<Difficulty?>(
            value: difficulty,
            hint: const Text('Difficulty: Any'),
            underline: const SizedBox.shrink(),
            items: const [
              DropdownMenuItem(value: null, child: Text('Any')),
              DropdownMenuItem(value: Difficulty.easy, child: Text('Easy')),
              DropdownMenuItem(value: Difficulty.medium, child: Text('Medium')),
              DropdownMenuItem(value: Difficulty.hard, child: Text('Hard')),
            ],
            onChanged: (v) => onChanged(v, language, avoidRepeats),
          ),
        ),
        // Language
        _Pill(
          child: DropdownButton<String?>(
            value: language ?? 'Any',
            hint: const Text('Language: Any'),
            underline: const SizedBox.shrink(),
            items: [
              for (final l in langs) DropdownMenuItem(value: l, child: Text(l)),
            ],
            onChanged: (v) =>
                onChanged(difficulty, v == 'Any' ? null : v, avoidRepeats),
          ),
        ),
        FilterChip(
          label: Text('Avoid repeats', style: TextStyle(color: Colors.black)),
          selected: avoidRepeats,
          onSelected: (v) => onChanged(difficulty, language, v),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  final Widget child;
  const _Pill({required this.child});
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: child,
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  final Challenge challenge;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onShare;
  final VoidCallback onCopy;
  final VoidCallback onDone;
  final int streak;

  const _ChallengeCard({
    required this.challenge,
    required this.isFavorite,
    required this.onFavorite,
    required this.onShare,
    required this.onCopy,
    required this.onDone,
    required this.streak,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: scheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.code),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    challenge.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                _DiffChip(difficulty: challenge.difficulty),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: -8,
              children: [
                for (final t in challenge.tags)
                  Chip(
                    label: Text(t, style: TextStyle(color: Colors.black)),
                    visualDensity: VisualDensity.compact,
                  ),
                Chip(
                  label: Text(
                    'Lang: ${challenge.languages.join('/')}',
                    style: TextStyle(color: Colors.black),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(challenge.description),
            const SizedBox(height: 16),
            Row(
              children: [
                IconButton(
                  tooltip: isFavorite ? 'Remove Favorite' : 'Save to Favorites',
                  onPressed: onFavorite,
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                  ),
                ),
                IconButton(
                  tooltip: 'Share',
                  onPressed: onShare,
                  icon: const Icon(Icons.ios_share),
                ),
                IconButton(
                  tooltip: 'Copy',
                  onPressed: onCopy,
                  icon: const Icon(Icons.copy),
                ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: onDone,
                  icon: const Icon(Icons.check_circle),
                  label: const Text('Mark Done'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.local_fire_department_rounded, size: 18),
                const SizedBox(width: 6),
                Text('Streak: $streak'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DiffChip extends StatelessWidget {
  final Difficulty difficulty;
  const _DiffChip({required this.difficulty});

  @override
  Widget build(BuildContext context) {
    final color = switch (difficulty) {
      Difficulty.easy => Colors.green,
      Difficulty.medium => Colors.orange,
      Difficulty.hard => Colors.red,
    };
    return Chip(
      label: Text(difficulty.label, style: TextStyle(color: Colors.black)),
      avatar: CircleAvatar(backgroundColor: color, radius: 6),
    );
  }
}

class FavoritesScreen extends StatelessWidget {
  final List<String> favoriteIds;
  const FavoritesScreen({super.key, required this.favoriteIds});

  @override
  Widget build(BuildContext context) {
    final favorites = kChallengeBank
        .where((c) => favoriteIds.contains(c.id))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: ListView.builder(
        itemCount: favorites.length,
        itemBuilder: (_, i) => ListTile(
          title: Text(favorites[i].title),
          subtitle: Text(
            favorites[i].description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: _DiffIcon(difficulty: favorites[i].difficulty),
        ),
      ),
    );
  }
}

class HistoryScreen extends StatelessWidget {
  final List<String> historyIds;
  const HistoryScreen({super.key, required this.historyIds});

  @override
  Widget build(BuildContext context) {
    final items = historyIds.reversed
        .map(
          (id) => kChallengeBank.firstWhere(
            (c) => c.id == id,
            orElse: () => Challenge(
              id: id,
              title: 'Unknown ($id)',
              description: 'Removed from bank',
              difficulty: Difficulty.easy,
            ),
          ),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: ListView.builder(
        itemCount: items.length,
        itemBuilder: (_, i) => ListTile(
          title: Text(items[i].title),
          subtitle: Text(
            items[i].description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: _DiffIcon(difficulty: items[i].difficulty),
        ),
      ),
    );
  }
}

class _DiffIcon extends StatelessWidget {
  final Difficulty difficulty;
  const _DiffIcon({required this.difficulty});
  @override
  Widget build(BuildContext context) {
    final icon = switch (difficulty) {
      Difficulty.easy => Icons.looks_one,
      Difficulty.medium => Icons.looks_two,
      Difficulty.hard => Icons.looks_3,
    };
    return Icon(icon);
  }
}
