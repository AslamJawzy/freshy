import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/validators.dart';
import '../../data/models/juice.dart';
import '../../providers/menu_provider.dart';
import '../widgets/option_selector.dart';
import '../widgets/ui_helpers.dart';

/// Add a NEW juice to the menu (opened with the + button on the Menu tab).
/// The juice is saved in Firebase with POST /menu.json
class AddJuiceScreen extends ConsumerStatefulWidget {
  const AddJuiceScreen({super.key});

  @override
  ConsumerState<AddJuiceScreen> createState() => _AddJuiceScreenState();
}

class _AddJuiceScreenState extends ConsumerState<AddJuiceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emojiController = TextEditingController(text: '🥤');
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _category = 'Fruit';
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emojiController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    // 1. Check the form. Stop if something is wrong.
    if (!_formKey.currentState!.validate()) return;

    // 2. Make a Juice object from what the user typed.
    String emoji = _emojiController.text.trim();
    if (emoji.isEmpty) emoji = '🥤';

    final juice = Juice(
      id: '', // Firebase gives the id
      name: _nameController.text.trim(),
      emoji: emoji,
      category: _category,
      price: double.parse(_priceController.text.trim()),
      description: _descriptionController.text.trim(),
      available: true,
    );

    // 3. Save it in Firebase.
    setState(() => _saving = true);
    try {
      await ref.read(menuProvider.notifier).addJuice(juice);
      if (!mounted) return;
      showMessage(context, '${juice.name} added to the menu ✅');
      Navigator.pop(context); // go back to the Menu
    } catch (e) {
      if (mounted) showMessage(context, e.toString(), isError: true);
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add new juice')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              key: const Key('juice_name'),
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Juice name',
                border: OutlineInputBorder(),
              ),
              validator: Validators.juiceName,
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('juice_emoji'),
              controller: _emojiController,
              decoration: const InputDecoration(
                labelText: 'Emoji icon (e.g. 🍓 🍍 🥭)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('juice_price'),
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Price (Rs.)',
                border: OutlineInputBorder(),
              ),
              validator: Validators.price,
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('juice_description'),
              controller: _descriptionController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            // Our custom component, same one used for Size and Sugar.
            OptionSelector(
              title: 'Category',
              icon: Icons.category,
              options: const ['Fruit', 'Detox', 'Smoothie'],
              selected: _category,
              onChanged: (value) => setState(() => _category = value),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              key: const Key('save_juice'),
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52)),
              icon: const Icon(Icons.add),
              label: const Text('Add to menu'),
            ),
          ],
        ),
      ),
    );
  }
}
