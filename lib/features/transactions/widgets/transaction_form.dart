import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../data/product_template_store.dart';
import '../controllers/transaction_controller.dart';
import 'customer/customer_section.dart';
import 'products/product_entry_form.dart';

class TransactionForm extends StatelessWidget {
  const TransactionForm({
    super.key,
    required this.controller,
    required this.productTemplates,
  });

  final TransactionController controller;
  final ProductTemplateStore productTemplates;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      CustomerSection(controller: controller),
      const SizedBox(height: 20),
      const Divider(height: 1, color: appBorder),
      const SizedBox(height: 20),
      ProductEntryForm(
        controller: controller,
        productTemplates: productTemplates,
      ),
    ],
  );
}
