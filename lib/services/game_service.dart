import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_models.dart';

class DeckService {
  static const String _customDecksKey = 'custom_decks';

  Future<List<Deck>> loadDefaultDecks() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/decks/default_decks.json');
      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList.map((json) => Deck.fromJson(json)).toList();
    } catch (e) {
      print('Error loading default decks: $e');
      return [];
    }
  }

  Future<List<Deck>> loadCustomDecks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? decksJson = prefs.getString(_customDecksKey);
    if (decksJson == null) return [];

    try {
      final List<dynamic> jsonList = json.decode(decksJson);
      return jsonList.map((json) => Deck.fromJson(json)).toList();
    } catch (e) {
      print('Error loading custom decks: $e');
      return [];
    }
  }

  Future<List<Deck>> loadAllDecks() async {
    final defaultDecks = await loadDefaultDecks();
    final customDecks = await loadCustomDecks();
    return [...defaultDecks, ...customDecks];
  }

  Future<void> saveCustomDeck(Deck deck) async {
    final customDecks = await loadCustomDecks();
    final existingIndex = customDecks.indexWhere((d) => d.id == deck.id);

    if (existingIndex >= 0) {
      customDecks[existingIndex] = deck;
    } else {
      customDecks.add(deck);
    }

    await _saveCustomDecks(customDecks);
  }

  Future<void> deleteCustomDeck(String deckId) async {
    final customDecks = await loadCustomDecks();
    customDecks.removeWhere((deck) => deck.id == deckId);
    await _saveCustomDecks(customDecks);
  }

  Future<void> _saveCustomDecks(List<Deck> decks) async {
    final prefs = await SharedPreferences.getInstance();
    final decksJson = json.encode(decks.map((d) => d.toJson()).toList());
    await prefs.setString(_customDecksKey, decksJson);
  }
}

class GameService {
  static const String _gameSessionKey = 'game_session';
  static const String _playersKey = 'players';

  Future<void> saveGameSession(GameSession session) async {
    final prefs = await SharedPreferences.getInstance();
    final sessionJson = json.encode(session.toJson());
    await prefs.setString(_gameSessionKey, sessionJson);
  }

  Future<GameSession?> loadGameSession() async {
    final prefs = await SharedPreferences.getInstance();
    final String? sessionJson = prefs.getString(_gameSessionKey);
    if (sessionJson == null) return null;

    try {
      final Map<String, dynamic> jsonData = json.decode(sessionJson);
      return GameSession.fromJson(jsonData);
    } catch (e) {
      print('Error loading game session: $e');
      return null;
    }
  }

  Future<void> clearGameSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_gameSessionKey);
  }

  Future<List<Player>> loadPlayers() async {
    final prefs = await SharedPreferences.getInstance();
    final String? playersJson = prefs.getString(_playersKey);
    if (playersJson == null) return [];

    try {
      final List<dynamic> jsonList = json.decode(playersJson);
      return jsonList.map((json) => Player.fromJson(json)).toList();
    } catch (e) {
      print('Error loading players: $e');
      return [];
    }
  }

  Future<void> savePlayers(List<Player> players) async {
    final prefs = await SharedPreferences.getInstance();
    final playersJson = json.encode(players.map((p) => p.toJson()).toList());
    await prefs.setString(_playersKey, playersJson);
  }

  Future<void> addPlayer(Player player) async {
    final players = await loadPlayers();
    players.add(player);
    await savePlayers(players);
  }

  Future<void> updatePlayer(Player player) async {
    final players = await loadPlayers();
    final index = players.indexWhere((p) => p.id == player.id);
    if (index >= 0) {
      players[index] = player;
      await savePlayers(players);
    }
  }

  Future<void> deletePlayer(String playerId) async {
    final players = await loadPlayers();
    players.removeWhere((player) => player.id == playerId);
    await savePlayers(players);
  }
}