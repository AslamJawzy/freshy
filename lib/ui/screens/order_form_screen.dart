import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/validators.dart';
import '../../data/models/juice.dart';
import '../../data/models/juice_order.dart';
import '../../providers/orders_provider.dart';
import '../widgets/juice_avatar.dart';
import '../widgets/option_selector.dart';
import '../widgets/quantity_stepper.dart';
import '../widgets/ui_helpers.dart';

/// CREATE a new order (juice given) or UPDATE an order (existingOrder given).
class OrderFormScreen extends ConsumerStatefulWidget {
  final Juice? juice;
  final JuiceOrder? existingOrder;

  const OrderFormScreen({super.key, this.juice, this.existingOrder});

  @override
  ConsumerState<OrderFormScreen> createState() => _OrderFormScreenState();
}

class _OrderFormScreenState extends ConsumerState<OrderFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _noteController = TextEditingController();

  late String _size;
  late String _sugar;
  late bool _withIce;
  late int _quantity;
  bool _saving = false;

  bool get _isEdit => widget.existingOrder != null;

  @override
  void initState() {
    super.initState();
    final order = widget.existingOrder;
    if (order != null) {
      // EDIT: start with the values of the old order.
      _size = order.size;
      _sugar = order.sugar;
      _withIce = order.withIce;
      _quantity = order.quantity;
      _noteController.text = order.note;
    } else {
      // NEW: start with default values.
      _size = 'Small';
      _sugar = 'Normal';
      _withIce = true;
      _quantity = 1;
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  /// Builds the order from what the user picked on the screen.
  JuiceOrder _buildOrder() {
    final old = widget.existingOrder;
    if (old != null) {
      return old.copyWith(
        size: _size,
        sugar: _sugar,
        withIce: _withIce,
        quantity: _quantity,
        note: _noteController.text.trim(),
      );
    }
    final juice = widget.juice!;
    return JuiceOrder(
      id: '',
      juiceId: juice.id,
      juiceName: juice.name,
      emoji: juice.emoji,
      unitPrice: juice.price,
      size: _size,
      sugar: _sugar,
      withIce: _withIce,
      quantity: _quantity,
      note: _noteController.text.trim(),
      status: 'Pending',
      createdAt: DateTime.now().toIso8601String(),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final notifier = ref.read(ordersProvider.notifier);
    try {
      if (_isEdit) {
        await notifier.updateOrder(_buildOrder());
        if (mounted) showMessage(context, 'Order updated ✅');
      } else {
        final online = await notifier.addOrder(_buildOrder());
        if (mounted) {
          showMessage(
              context,
              online
                  ? 'Order placed! 🍹'
                  : 'You are offline. Order saved and will be sent later.');
        }
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) showMessage(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = _buildOrder(); // used for the live total
    final category = widget.juice?.category ?? 'Fruit';

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit order' : 'Make your order')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                JuiceAvatar(emoji: order.emoji, category: category),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(order.juiceName,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 24),
            OptionSelector(
              title: 'Size',
              icon: Icons.local_drink,
              options: JuiceOrder.sizePrice.keys.toList(),
              selected: _size,
              onChanged: (value) => setState(() => _size = value),
            ),
            const SizedBox(height: 20),
            OptionSelector(
              title: 'Sugar level',
              icon: Icons.icecream_outlined,
              options: JuiceOrder.sugarLevels,
              selected: _sugar,
              onChanged: (value) => setState(() => _sugar = value),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Add ice 🧊'),
              value: _withIce,
              onChanged: (value) => setState(() => _withIce = value),
            ),
            Row(
              children: [
                const Text('Quantity',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const Spacer(),
                QuantityStepper(
                  value: _quantity,
                  onChanged: (value) => setState(() => _quantity = value),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('order_note'),
              controller: _noteController,
              maxLength: 100,
              decoration: const InputDecoration(
                labelText: 'Note for the juice bar (optional)',
                hintText: 'e.g. no ginger please',
                border: OutlineInputBorder(),
              ),
              validator: Validators.note,
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Text('Total',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        const Spacer(),
                        Text('Rs. ${order.total.toStringAsFixed(0)}',
                            key: const Key('order_total'),
                            style: const TextStyle(
                                fontSize: 22, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(order.priceBreakdown,
                          style: const TextStyle(fontSize: 12)),
                    ),
                    const Divider(),
                    const Row(
                      children: [
                        Text('💵', style: TextStyle(fontSize: 20)),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text('Payment: ${JuiceOrder.payment}',
                              style: TextStyle(fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const Key('save_order'),
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52)),
              icon: Icon(_isEdit ? Icons.save : Icons.check_circle),
              label: Text(_isEdit ? 'Save changes' : 'Place order'),
            ),
          ],
        ),
      ),
    );
  }
}
