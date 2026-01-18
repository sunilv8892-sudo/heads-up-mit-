import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('About'),
            subtitle: const Text('Heads Up MIT v1.0.0'),
            onTap: () => _showAboutDialog(context),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip),
            title: const Text('Privacy'),
            subtitle: const Text('How we handle your data'),
            onTap: () => _showPrivacyDialog(context),
          ),
          ListTile(
            leading: const Icon(Icons.help),
            title: const Text('How to Play'),
            subtitle: const Text('Learn the rules'),
            onTap: () => _showHowToPlayDialog(context),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About Heads Up MIT'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Version: 1.0.0'),
            SizedBox(height: 8),
            Text('A fun charades game with camera recording!'),
            SizedBox(height: 8),
            Text('Features:'),
            Text('• Custom decks creation'),
            Text('• Player management'),
            Text('• Video recording'),
            Text('• Score tracking'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Heads Up MIT takes your privacy seriously. Here\'s what we do with your data:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              Text('✅ What we collect:'),
              Text('• Player names (stored locally)'),
              Text('• Custom decks you create'),
              Text('• Game scores'),
              Text('• Video recordings (saved locally)'),
              SizedBox(height: 12),
              Text('❌ What we don\'t do:'),
              Text('• Upload data to servers'),
              Text('• Share data with third parties'),
              Text('• Track your location'),
              Text('• Collect personal information'),
              SizedBox(height: 12),
              Text(
                'All data stays on your device. You can delete videos and data anytime.',
                style: TextStyle(fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showHowToPlayDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('How to Play'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Heads Up is a fun charades game! Here\'s how to play:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              Text('🎯 Objective:'),
              Text('Act out words without speaking while others guess!'),
              SizedBox(height: 12),
              Text('🎮 How to play:'),
              Text('1. Choose a deck of words'),
              Text('2. Select 2+ players'),
              Text('3. Hold phone to forehead'),
              Text('4. Act out the word shown'),
              Text('5. Teammates guess the word'),
              Text('6. Pass if too hard'),
              SizedBox(height: 12),
              Text('📱 Features:'),
              Text('• Camera records your reactions'),
              Text('• 30-second timer per word'),
              Text('• Score tracking'),
              Text('• Custom decks'),
              SizedBox(height: 12),
              Text(
                'Have fun and laugh a lot! 🎉',
                style: TextStyle(fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it!'),
          ),
        ],
      ),
    );
  }
}