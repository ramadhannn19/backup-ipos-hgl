import 'package:flutter/material.dart';

import '../transaction_controller.dart';
import 'customer_section.dart';
import 'product_entry_form.dart';

class TransactionForm extends StatelessWidget {
  const TransactionForm({super.key, required this.controller});

  final TransactionController controller;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      CustomerSection(controller: controller),
      const SizedBox(height: 25),
      ProductEntryForm(controller: controller),
    ],
  );
}
