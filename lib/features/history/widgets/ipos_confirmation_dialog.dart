import 'package:flutter/material.dart';

import '../../transactions/models/sale.dart';

class IposConfirmationDialog extends StatefulWidget {
  const IposConfirmationDialog({super.key, required this.saleId});

  final String saleId;

  @override
  State<IposConfirmationDialog> createState() => _IposConfirmationDialogState();
}

class _IposConfirmationDialogState extends State<IposConfirmationDialog> {
  IposEmployee? _selectedEmployee;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Konfirmasi input IPOS5'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Pilih karyawan yang sudah menginput ${widget.saleId} ke IPOS 5.'),
        const SizedBox(height: 12),
        RadioGroup<IposEmployee>(
          groupValue: _selectedEmployee,
          onChanged: (employee) => setState(() => _selectedEmployee = employee),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final employee in IposEmployee.values)
                RadioListTile<IposEmployee>(
                  value: employee,
                  title: Text(employee.label),
                  dense: true,
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
            ],
          ),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Batal'),
      ),
      FilledButton(
        onPressed: _selectedEmployee == null
            ? null
            : () => Navigator.pop(context, _selectedEmployee),
        child: const Text('Konfirmasi DONE'),
      ),
    ],
  );
}
