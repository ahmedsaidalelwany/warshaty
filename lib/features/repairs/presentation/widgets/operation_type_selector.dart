import 'package:flutter/material.dart';
import 'package:warshaty/core/l10n/l10n_extension.dart';

import 'package:warshaty/features/repairs/domain/entities/operation_type.dart';

class OperationTypeSelector extends StatelessWidget {
  const OperationTypeSelector({
    super.key,
    required this.selectedType,
    required this.onChanged,
  });

  final OperationType selectedType;
  final ValueChanged<OperationType> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<OperationType>(
      segments: [
        ButtonSegment<OperationType>(
          value: OperationType.maintenance,
          label: Text(context.l10n.operationMaintenance),
        ),
        ButtonSegment<OperationType>(
          value: OperationType.sparePartSale,
          label: Text(context.l10n.operationSparePartSale),
        ),
        ButtonSegment<OperationType>(
          value: OperationType.oilChange,
          label: Text(context.l10n.operationOilChange),
        ),
      ],
      selected: {selectedType},
      onSelectionChanged: (Set<OperationType> newSelection) {
        onChanged(newSelection.first);
      },
      showSelectedIcon: false,
    );
  }
}
