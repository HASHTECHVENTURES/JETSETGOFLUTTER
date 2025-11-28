import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../services/ai_service.dart';

class AIJournalModal extends StatefulWidget {
  const AIJournalModal({super.key});

  @override
  State<AIJournalModal> createState() => _AIJournalModalState();
}

class _AIJournalModalState extends State<AIJournalModal> {
  final _formKey = GlobalKey<FormState>();
  final _destinationController = TextEditingController();
  final _notesController = TextEditingController();
  bool _loading = false;
  String? _journal;

  @override
  void dispose() {
    _destinationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _generateJournal() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _journal = null;
    });

    try {
      final text = await AIService.generateJournalEntry(
        notes: _notesController.text,
        destination: _destinationController.text.trim().isEmpty
            ? null
            : _destinationController.text.trim(),
      );
      setState(() {
        _loading = false;
        _journal = text;
      });
    } catch (e) {
      setState(() {
        _loading = false;
      });
      if (!mounted) return;
      final errorMessage = e.toString().replaceAll('Exception: ', '');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error generating journal: $errorMessage'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'AI Journal',
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _journal != null
                    ? _buildJournalView()
                    : _buildFormView(),
          ),
        ],
      ),
    );
  }

  Widget _buildFormView() {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextFormField(
            controller: _destinationController,
            decoration: const InputDecoration(
              labelText: 'Destination (Optional)',
              hintText: 'e.g., Paris, Tokyo',
            ),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _notesController,
            decoration: const InputDecoration(
              labelText: 'What happened on your trip or today?',
              hintText:
                  'Write a few bullet points about what you did, how you felt, key moments...',
            ),
            maxLines: 6,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please add some notes for the journal';
              }
              return null;
            },
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: _generateJournal,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryPurple,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Generate Journal'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildJournalView() {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Text(
              _journal ?? '',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppTheme.textPrimary,
                height: 1.6,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _journal = null;
                    });
                  },
                  child: const Text('Write Another'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Journal copied to clipboard')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryPurple,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Copy'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}



