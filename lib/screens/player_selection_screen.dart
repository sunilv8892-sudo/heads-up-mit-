import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../services/game_service.dart';
import 'game_screen.dart';

class PlayerSelectionScreen extends StatefulWidget {
  final Deck selectedDeck;

  const PlayerSelectionScreen({super.key, required this.selectedDeck});

  @override
  State<PlayerSelectionScreen> createState() => _PlayerSelectionScreenState();
}

class _PlayerSelectionScreenState extends State<PlayerSelectionScreen> {
  final GameService _gameService = GameService();
  List<Player> _availablePlayers = [];
  List<Player> _selectedPlayers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPlayers();
  }

  Future<void> _loadPlayers() async {
    setState(() => _isLoading = true);
    final players = await _gameService.loadPlayers();
    setState(() {
      _availablePlayers = players;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Players'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          // Selected deck info
          Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      widget.selectedDeck.icon,
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.selectedDeck.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        '${widget.selectedDeck.words.length} words',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Selected players
          if (_selectedPlayers.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Selected Players (${_selectedPlayers.length})',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _selectedPlayers.map((player) {
                      return Chip(
                        label: Text(player.name),
                        onDeleted: () => _removePlayer(player),
                        backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

          // Available players
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _availablePlayers.isEmpty
                    ? _buildEmptyState()
                    : _buildPlayerList(),
          ),

          // Start game button
          if (_selectedPlayers.length >= 2)
            Container(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton(
                onPressed: _startGame,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: Text('Start Game (${_selectedPlayers.length} players)'),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNewPlayer,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No players yet',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Add players to start playing!',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _addNewPlayer,
            icon: const Icon(Icons.add),
            label: const Text('Add Player'),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _availablePlayers.length,
      itemBuilder: (context, index) {
        final player = _availablePlayers[index];
        final isSelected = _selectedPlayers.contains(player);

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: isSelected
                  ? Theme.of(context).colorScheme.primary
                  : Colors.grey[300],
              child: Text(
                player.name[0].toUpperCase(),
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(player.name),
            subtitle: Text('Score: ${player.score}'),
            trailing: isSelected
                ? const Icon(Icons.check_circle, color: Colors.green)
                : const Icon(Icons.add_circle_outline),
            onTap: () => _togglePlayerSelection(player),
          ),
        );
      },
    );
  }

  void _togglePlayerSelection(Player player) {
    setState(() {
      if (_selectedPlayers.contains(player)) {
        _selectedPlayers.remove(player);
      } else {
        _selectedPlayers.add(player);
      }
    });
  }

  void _removePlayer(Player player) {
    setState(() {
      _selectedPlayers.remove(player);
    });
  }

  void _addNewPlayer() async {
    final playerName = await _showAddPlayerDialog();
    if (playerName != null && playerName.isNotEmpty) {
      final newPlayer = Player(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: playerName,
      );

      await _gameService.addPlayer(newPlayer);
      _loadPlayers();
    }
  }

  Future<String?> _showAddPlayerDialog() async {
    String playerName = '';

    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Player'),
        content: TextField(
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Enter player name',
            border: OutlineInputBorder(),
          ),
          onChanged: (value) => playerName = value,
          onSubmitted: (value) {
            Navigator.of(context).pop(value);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(playerName),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _startGame() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => GameScreen(selectedDeck: widget.selectedDeck)),
    );
  }
}