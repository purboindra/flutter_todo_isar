import 'package:flutter/material.dart';
import 'package:flutter_todo_minimal/data/chip_status_model.dart';

class ChipStatusWidget extends StatelessWidget {
  const ChipStatusWidget({
    super.key,
    required this.status,
    required this.isSelect,
    required this.onTap,
  });

  final ChipStatusModel status;
  final bool isSelect;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Chip(
          label: Text(status.label),
          backgroundColor: isSelect
              ? Colors.blue.shade100
              : Colors.grey.shade300,
          side: BorderSide(color: isSelect ? Colors.blue : Colors.transparent),
        ),
      ),
    );
  }
}
