import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/flashcard_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/form_widgets.dart';

/// Screen for adding a new flashcard with validation.
class AddFlashcardScreen extends StatefulWidget {
  const AddFlashcardScreen({super.key});

  @override
  State<AddFlashcardScreen> createState() => _AddFlashcardScreenState();
}

class _AddFlashcardScreenState extends State<AddFlashcardScreen> {
  final _formKey = GlobalKey<FormState>();
  final _questionController = TextEditingController();
  final _answerController = TextEditingController();

  int? _selectedCategoryId;
  String _selectedDifficulty = 'Easy';
  bool _isSaving = false;

  @override
  void dispose() {
    _questionController.dispose();
    _answerController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      await context.read<FlashcardProvider>().addFlashcard(
            question: _questionController.text,
            answer: _answerController.text,
            categoryId: _selectedCategoryId,
            difficulty: _selectedDifficulty,
          );
      if (mounted) {
        _reset();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Flashcard added!'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _reset() {
    _formKey.currentState?.reset();
    _questionController.clear();
    _answerController.clear();
    setState(() {
      _selectedCategoryId = null;
      _selectedDifficulty = 'Easy';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<FlashcardProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Flashcard'),
        automaticallyImplyLeading: false,
        actions: [
          TextButton(
            onPressed: _reset,
            child: const Text('Reset'),
          ),
        ],
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Form(
          key: _formKey,
          child: ListView(
            padding: kScreenPadding,
            children: [
              const SizedBox(height: 8),

              // ── Header ─────────────────────────────────────────────────
              const FormSectionHeader(
                icon: Icons.add_card_rounded,
                title: 'New Flashcard',
                subtitle: 'Fill in the details below to create a new card',
              ),
              const SizedBox(height: 24),

              // ── Question ───────────────────────────────────────────────
              Text(
                'Question *',
                style: theme.textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _questionController,
                minLines: 3,
                maxLines: 6,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Enter your question…',
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(bottom: 52),
                    child: Icon(Icons.help_outline_rounded),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Question is required';
                  }
                  if (v.trim().length < 5) {
                    return 'Question is too short';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // ── Answer ─────────────────────────────────────────────────
              Text(
                'Answer *',
                style: theme.textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _answerController,
                minLines: 3,
                maxLines: 8,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Enter the answer…',
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(bottom: 52),
                    child: Icon(Icons.lightbulb_outline_rounded),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Answer is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // ── Category ───────────────────────────────────────────────
              Text(
                'Category (optional)',
                style: theme.textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<int?>(
                value: _selectedCategoryId,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.folder_outlined),
                  hintText: 'Select a category',
                ),
                items: [
                  const DropdownMenuItem(value: null, child: Text('None')),
                  ...provider.categories.map(
                    (c) => DropdownMenuItem(value: c.id, child: Text(c.name)),
                  ),
                ],
                onChanged: (v) => setState(() => _selectedCategoryId = v),
              ),
              const SizedBox(height: 20),

              // ── Difficulty ─────────────────────────────────────────────
              Text(
                'Difficulty (optional)',
                style: theme.textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              DifficultySelector(
                selected: _selectedDifficulty,
                onChanged: (d) => setState(() => _selectedDifficulty = d),
              ),
              const SizedBox(height: 32),

              // ── Save button ────────────────────────────────────────────
              FilledButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save_rounded),
                label: Text(_isSaving ? 'Saving…' : 'Save Flashcard'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
