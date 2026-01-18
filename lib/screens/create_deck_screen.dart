import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../services/game_service.dart';

class CreateDeckScreen extends StatefulWidget {
  final Deck? deck;

  const CreateDeckScreen({super.key, this.deck});

  @override
  State<CreateDeckScreen> createState() => _CreateDeckScreenState();
}

class _CreateDeckScreenState extends State<CreateDeckScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _wordsController = TextEditingController();
  String _selectedIcon = '🎯';

  final List<String> _availableIcons = [
    '🎯', '🎮', '🎲', '🎪', '🎨', '🎭', '🎪', '🎸', '🎺', '🎹',
    '⚽', '🏀', '🏈', '⚾', '🎾', '🏐', '🏓', '🏸', '🥍', '🏏',
    '🍕', '🍔', '🍟', '🌭', '🍿', '🍩', '🍪', '🧁', '🍰', '🍫',
    '🐶', '🐱', '🐭', '🐹', '🐰', '🦊', '🐻', '🐼', '🐨', '🐯',
    '🌍', '🌎', '🌏', '🌞', '🌝', '🌙', '⭐', '🌟', '✨', '🔥',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.deck != null) {
      _nameController.text = widget.deck!.name;
      _descriptionController.text = widget.deck!.description;
      _wordsController.text = widget.deck!.words.join('\n');
      _selectedIcon = widget.deck!.icon;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _wordsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deck == null ? 'Create Deck' : 'Edit Deck'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          TextButton(
            onPressed: _saveDeck,
            child: const Text(
              'Save',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Icon Selection
            const Text(
              'Choose an Icon',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              height: 60,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(8),
                        bottomLeft: Radius.circular(8),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        _selectedIcon,
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: _showIconPicker,
                      child: const Text('Tap to change icon'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Deck Name
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Deck Name',
                hintText: 'Enter a name for your deck',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a deck name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Description
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'Brief description of the deck',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a description';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            // Words
            const Text(
              'Words (one per line)',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _wordsController,
              decoration: const InputDecoration(
                hintText: 'Enter words for the deck, one per line\nExample:\nApple\nBanana\nOrange',
                border: OutlineInputBorder(),
              ),
              maxLines: 10,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter at least one word';
                }
                final words = value.split('\n').where((word) => word.trim().isNotEmpty).toList();
                if (words.length < 3) {
                  return 'Please enter at least 3 words';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Text(
              'Tip: Enter one word per line. Minimum 3 words required.',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showIconPicker() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose an Icon'),
        content: Container(
          width: double.maxFinite,
          height: 300,
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 6,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: _availableIcons.length,
            itemBuilder: (context, index) {
              final icon = _availableIcons[index];
              return InkWell(
                onTap: () {
                  setState(() => _selectedIcon = icon);
                  Navigator.of(context).pop();
                },
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: _selectedIcon == icon
                          ? Theme.of(context).colorScheme.primary
                          : Colors.grey[300]!,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      icon,
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _saveDeck() async {
    if (!_formKey.currentState!.validate()) return;

    final words = _wordsController.text
        .split('\n')
        .map((word) => word.trim())
        .where((word) => word.isNotEmpty)
        .toList();

    final deck = Deck(
      id: widget.deck?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      icon: _selectedIcon,
      words: words,
      isCustom: true,
    );

    final deckService = DeckService();
    await deckService.saveCustomDeck(deck);

    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }
}