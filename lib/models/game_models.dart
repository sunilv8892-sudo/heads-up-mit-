class Deck {
  final String id;
  final String name;
  final String description;
  final String icon;
  final List<String> words;
  final bool isCustom;

  Deck({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.words,
    this.isCustom = false,
  });

  factory Deck.fromJson(Map<String, dynamic> json) {
    return Deck(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      icon: json['icon'],
      words: List<String>.from(json['words']),
      isCustom: json['isCustom'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon': icon,
      'words': words,
      'isCustom': isCustom,
    };
  }

  Deck copyWith({
    String? id,
    String? name,
    String? description,
    String? icon,
    List<String>? words,
    bool? isCustom,
  }) {
    return Deck(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      words: words ?? this.words,
      isCustom: isCustom ?? this.isCustom,
    );
  }
}

class Player {
  final String id;
  final String name;
  int score;

  Player({
    required this.id,
    required this.name,
    this.score = 0,
  });

  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      id: json['id'],
      name: json['name'],
      score: json['score'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'score': score,
    };
  }

  Player copyWith({
    String? id,
    String? name,
    int? score,
  }) {
    return Player(
      id: id ?? this.id,
      name: name ?? this.name,
      score: score ?? this.score,
    );
  }
}

class GameSession {
  final List<Player> players;
  final Deck deck;
  final int roundTime;
  final List<String> usedWords;
  int currentPlayerIndex;
  int currentRound;

  GameSession({
    required this.players,
    required this.deck,
    this.roundTime = 30,
    this.usedWords = const [],
    this.currentPlayerIndex = 0,
    this.currentRound = 1,
  });

  Player get currentPlayer => players[currentPlayerIndex];

  String? getNextWord() {
    final availableWords = deck.words.where((word) => !usedWords.contains(word)).toList();
    if (availableWords.isEmpty) return null;
    availableWords.shuffle();
    return availableWords.first;
  }

  void markWordUsed(String word) {
    usedWords.add(word);
  }

  void nextPlayer() {
    currentPlayerIndex = (currentPlayerIndex + 1) % players.length;
    if (currentPlayerIndex == 0) {
      currentRound++;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'players': players.map((p) => p.toJson()).toList(),
      'deck': deck.toJson(),
      'roundTime': roundTime,
      'usedWords': usedWords,
      'currentPlayerIndex': currentPlayerIndex,
      'currentRound': currentRound,
    };
  }

  factory GameSession.fromJson(Map<String, dynamic> json) {
    return GameSession(
      players: (json['players'] as List).map((p) => Player.fromJson(p)).toList(),
      deck: Deck.fromJson(json['deck']),
      roundTime: json['roundTime'] ?? 30,
      usedWords: List<String>.from(json['usedWords'] ?? []),
      currentPlayerIndex: json['currentPlayerIndex'] ?? 0,
      currentRound: json['currentRound'] ?? 1,
    );
  }
}