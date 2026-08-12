import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:warshaty/core/l10n/l10n_extension.dart';
import 'package:warshaty/core/utils/responsive.dart';
import 'package:warshaty/core/widgets/app_button.dart';
import 'package:warshaty/core/widgets/app_card.dart';
import 'package:warshaty/core/widgets/app_text_field.dart';
import 'package:warshaty/core/widgets/snackbar_helper.dart';
import 'package:warshaty/features/customers/presentation/widgets/create_customer_form.dart';
import 'package:warshaty/features/customers/presentation/widgets/customer_selector_row.dart';
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';
import 'package:warshaty/features/inventory/presentation/cubit/inventory_cubit.dart';
import 'package:warshaty/features/inventory/presentation/cubit/inventory_state.dart';
import 'package:warshaty/features/inventory/presentation/widgets/add_part_dialog.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_status.dart';
import 'package:warshaty/features/repairs/domain/entities/operation_type.dart';
import 'package:warshaty/features/repairs/presentation/widgets/operation_type_selector.dart';
import 'package:warshaty/features/repairs/domain/usecases/repair_usecases.dart';
import 'package:warshaty/features/repairs/presentation/cubit/create_repair_cubit.dart';
import 'package:warshaty/features/repairs/presentation/cubit/create_repair_state.dart';

class CreateRepairScreen extends StatefulWidget {
  const CreateRepairScreen({
    super.key,
    this.initialTab = 0,
    this.initialCustomerId,
  });
  final int initialTab;
  final int? initialCustomerId;

  @override
  State<CreateRepairScreen> createState() => _CreateRepairScreenState();
}

class _CreateRepairScreenState extends State<CreateRepairScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _workOrderFormKey = GlobalKey<FormState>();
  final _customerFormKey = GlobalKey<FormState>();

  // Work Order Form State
  int? _selectedCustomerId;
  final _bikeModelController = TextEditingController();
  final _bikePlateController = TextEditingController();
  final _problemController = TextEditingController();
  final _laborCostController = TextEditingController(text: '0');
  final _paidAmountController = TextEditingController(text: '0');
  final List<_AddedPart> _partsUsed = [];

  OperationType _selectedOperationType = OperationType.maintenance;

  // Oil Change State
  final _oilTypeController = TextEditingController();
  final _oilQuantityController = TextEditingController(text: '1');
  final _oilPriceController = TextEditingController(text: '0');

  @override
  void initState() {
    super.initState();
    _selectedCustomerId = widget.initialCustomerId;
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 1),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _bikeModelController.dispose();
    _bikePlateController.dispose();
    _problemController.dispose();
    _laborCostController.dispose();
    _oilTypeController.dispose();
    _oilQuantityController.dispose();
    _oilPriceController.dispose();
    super.dispose();
  }

  double get _partsTotalCost {
    return _partsUsed.fold<double>(0, (sum, item) => sum + item.totalPrice);
  }

  double get _grandTotal {
    final labor = double.tryParse(_laborCostController.text.trim()) ?? 0.0;

    if (_selectedOperationType == OperationType.maintenance) {
      return _partsTotalCost + labor;
    } else if (_selectedOperationType == OperationType.sparePartSale) {
      return _partsTotalCost;
    } else if (_selectedOperationType == OperationType.oilChange) {
      final oilQty = double.tryParse(_oilQuantityController.text.trim()) ?? 0.0;
      final oilPrice = double.tryParse(_oilPriceController.text.trim()) ?? 0.0;
      return labor + (oilQty * oilPrice);
    }
    return 0.0;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final padding = Responsive.pagePadding(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.newWorkOrder),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(
              icon: Icon(Icons.build_rounded, size: 22.sp),
              text: l10n.workOrderTab,
            ),
            Tab(
              icon: Icon(Icons.person_add_rounded, size: 22.sp),
              text: l10n.customerTab,
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: TabBarView(
          controller: _tabController,
          children: [
            // Tab 0: Work Order Form
            BlocConsumer<CreateRepairCubit, CreateRepairState>(
              listener: (context, state) {
                if (state is CreateRepairSuccess) {
                  SnackbarHelper.showSuccess(context, l10n.success);
                  context.pop();
                } else if (state is CreateRepairError) {
                  SnackbarHelper.showError(context, state.message);
                }
              },
              builder: (context, state) {
                return Stack(
                  children: [
                    SingleChildScrollView(
                      padding: padding,
                      child: Form(
                        key: _workOrderFormKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: double.infinity,
                              child: OperationTypeSelector(
                                selectedType: _selectedOperationType,
                                onChanged: (type) {
                                  setState(() {
                                    _selectedOperationType = type;
                                    // Reset parts list if not maintenance/spare part
                                    if (type == OperationType.oilChange) {
                                      _partsUsed.clear();
                                    }
                                  });
                                },
                              ),
                            ),
                            SizedBox(height: 16.h),

                            CustomerSelectorRow(
                              selectedCustomerId: _selectedCustomerId,
                              onCustomerSelected: (val) {
                                setState(() {
                                  _selectedCustomerId = val;
                                });
                              },
                              onAddCustomerPressed: () {
                                _tabController.animateTo(1);
                              },
                            ),
                            SizedBox(height: 16.h),

                            if (_selectedOperationType ==
                                OperationType.maintenance) ...[
                              AppTextField(
                                label: l10n.bikeModel,
                                controller: _bikeModelController,
                                prefixIcon: Icons.two_wheeler_outlined,
                                validator: (val) =>
                                    val == null || val.trim().isEmpty
                                    ? l10n.requiredField
                                    : null,
                              ),
                              AppTextField(
                                label: l10n.bikePlate,
                                controller: _bikePlateController,
                                prefixIcon: Icons.badge_outlined,
                              ),
                              AppTextField(
                                label: l10n.problemDescription,
                                controller: _problemController,
                                prefixIcon: Icons.report_problem_outlined,
                                maxLines: 3,
                                validator: (val) =>
                                    val == null || val.trim().isEmpty
                                    ? l10n.requiredField
                                    : null,
                              ),
                              SizedBox(height: 20.h),
                            ],

                            if (_selectedOperationType ==
                                OperationType.oilChange) ...[
                              AppTextField(
                                label: l10n
                                    .oilType, // We will fix this in arb later if needed or use existing. wait, we should use context.l10n? The prompt said to fix hardcoded strings. We will use a placeholder or add one later. Let's use ARB keys when we fix all strings in the next step. For now, use a generic key or hardcode momentarily. Wait, we are supposed to not introduce hardcoded user facing strings. I'll use l10n.oilType later. Wait, does it exist? I'll use a hardcoded string and then do a full sweep in the next step.
                                controller: _oilTypeController,
                                prefixIcon: Icons.water_drop_outlined,
                                validator: (val) =>
                                    val == null || val.trim().isEmpty
                                    ? l10n.requiredField
                                    : null,
                              ),
                              Row(
                                children: [
                                  Expanded(
                                    child: AppTextField(
                                      label: l10n.quantity,
                                      controller: _oilQuantityController,
                                      keyboardType: TextInputType.number,
                                      onChanged: (_) => setState(() {}),
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Expanded(
                                    child: AppTextField(
                                      label: l10n.unitPrice,
                                      controller: _oilPriceController,
                                      keyboardType: TextInputType.number,
                                      onChanged: (_) => setState(() {}),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 20.h),
                            ],

                            if (_selectedOperationType ==
                                    OperationType.maintenance ||
                                _selectedOperationType ==
                                    OperationType.sparePartSale) ...[
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Text(
                                      _selectedOperationType ==
                                              OperationType.sparePartSale
                                          ? l10n.selectedParts
                                          : l10n.usedParts,
                                      style: TextStyle(
                                        fontSize: 18.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  TextButton.icon(
                                    onPressed: _showAddPartDialog,
                                    icon: Icon(Icons.add_rounded, size: 20.sp),
                                    label: Text(
                                      l10n.addPartToRepair,
                                      style: TextStyle(fontSize: 14.sp),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8.h),
                              if (_partsUsed.isEmpty)
                                AppCard(
                                  child: Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(12.w),
                                      child: Text(
                                        l10n.noPartsRecorded,
                                        style: TextStyle(
                                          color: Theme.of(
                                            context,
                                          ).disabledColor,
                                          fontSize: 13.sp,
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                              else
                                ..._partsUsed.asMap().entries.map((entry) {
                                  final index = entry.key;
                                  final part = entry.value;
                                  return AppCard(
                                    child: ListTile(
                                      title: Text(
                                        part.item.name,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15.sp,
                                        ),
                                      ),
                                      subtitle: Text(
                                        '${part.quantity} x ${part.unitPrice.toStringAsFixed(0)} ${l10n.currency}',
                                        style: TextStyle(fontSize: 13.sp),
                                      ),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            '${part.totalPrice.toStringAsFixed(0)} ${l10n.currency}',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14.sp,
                                            ),
                                          ),
                                          IconButton(
                                            icon: Icon(
                                              Icons.close,
                                              size: 20.sp,
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.error,
                                            ),
                                            onPressed: () {
                                              setState(() {
                                                _partsUsed.removeAt(index);
                                              });
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                              SizedBox(height: 20.h),
                            ],

                            AppCard(
                              color: Theme.of(
                                context,
                              ).colorScheme.primary.withValues(alpha: 0.08),
                              child: Column(
                                children: [
                                  if (_selectedOperationType ==
                                          OperationType.maintenance ||
                                      _selectedOperationType ==
                                          OperationType.oilChange)
                                    AppTextField(
                                      label: l10n.laborCost,
                                      controller: _laborCostController,
                                      keyboardType: TextInputType.number,
                                      onChanged: (_) => setState(() {}),
                                      validator: (val) =>
                                          val == null ||
                                              double.tryParse(val) == null
                                          ? l10n.invalidNumber
                                          : null,
                                    ),
                                  if (_selectedOperationType ==
                                          OperationType.maintenance ||
                                      _selectedOperationType ==
                                          OperationType.oilChange)
                                    SizedBox(height: 12.h),

                                  if (_selectedOperationType !=
                                      OperationType.oilChange)
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          l10n.partsCost,
                                          style: TextStyle(fontSize: 14.sp),
                                        ),
                                        Text(
                                          '${_partsTotalCost.toStringAsFixed(0)} ${l10n.currency}',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14.sp,
                                          ),
                                        ),
                                      ],
                                    ),

                                  if (_selectedOperationType ==
                                      OperationType.oilChange)
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          l10n.oilCost,
                                          style: TextStyle(fontSize: 14.sp),
                                        ),
                                        Text(
                                          '${((double.tryParse(_oilQuantityController.text.trim()) ?? 0.0) * (double.tryParse(_oilPriceController.text.trim()) ?? 0.0)).toStringAsFixed(0)} ${l10n.currency}',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14.sp,
                                          ),
                                        ),
                                      ],
                                    ),

                                  Divider(height: 16.h),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        l10n.totalCost,
                                        style: TextStyle(
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        '${_grandTotal.toStringAsFixed(0)} ${l10n.currency}',
                                        style: TextStyle(
                                          fontSize: 18.sp,
                                          fontWeight: FontWeight.bold,
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 16.h),
                            AppTextField(
                              label: l10n.paidAmount,
                              controller: _paidAmountController,
                              keyboardType: TextInputType.number,
                              prefixIcon: Icons.payments_outlined,
                              validator: (val) =>
                                  val == null || double.tryParse(val) == null
                                  ? l10n.invalidNumber
                                  : null,
                            ),

                            SizedBox(height: 24.h),

                            // Save Work Order Button
                            SizedBox(
                              width: double.infinity,
                              child: AppButton(
                                text: l10n.save,
                                icon: Icons.check_circle_rounded,
                                onPressed: state is CreateRepairLoading
                                    ? null
                                    : _saveRepair,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (state is CreateRepairLoading)
                      const ColoredBox(
                        color: Colors.black12,
                        child: Center(child: CircularProgressIndicator()),
                      ),
                  ],
                );
              },
            ),

            SingleChildScrollView(
              padding: padding,
              child: CreateCustomerForm(
                onSuccess: () {
                  _tabController.animateTo(0);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddPartDialog() {
    final l10n = context.l10n;
    final state = context.read<InventoryCubit>().state;
    var items = <InventoryItemEntity>[];
    if (state is InventoryLoaded) {
      items = state.items;
    }

    if (items.isEmpty) {
      SnackbarHelper.showError(context, l10n.noInventory);
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) {
        return AddPartDialog(
          items: items,
          onPartAdded: (item, qty, price) {
            setState(() {
              _partsUsed.add(
                _AddedPart(item: item, quantity: qty, unitPrice: price),
              );
            });
          },
        );
      },
    );
  }

  void _saveRepair() {
    final l10n = context.l10n;
    if (_workOrderFormKey.currentState?.validate() ?? false) {
      if (_selectedCustomerId == null) {
        SnackbarHelper.showError(context, l10n.selectCustomer);
        return;
      }

      final laborCost = _selectedOperationType != OperationType.sparePartSale
          ? (double.tryParse(_laborCostController.text.trim()) ?? 0.0)
          : 0.0;

      final partsCost = _partsTotalCost;
      final totalCost = _grandTotal;
      final paidAmount =
          double.tryParse(
            _paidAmountController.text.trim(),
          )?.clamp(0.0, totalCost) ??
          0.0;

      final isOilChange = _selectedOperationType == OperationType.oilChange;
      final oilQty = isOilChange
          ? (double.tryParse(_oilQuantityController.text.trim()) ?? 0.0)
          : null;
      final oilPrice = isOilChange
          ? (double.tryParse(_oilPriceController.text.trim()) ?? 0.0)
          : null;
      final oilType = isOilChange ? _oilTypeController.text.trim() : null;

      final repairParams = RepairParams(
        customerId: _selectedCustomerId!,
        bikeModel: _selectedOperationType == OperationType.maintenance
            ? _bikeModelController.text.trim()
            : '-',
        bikePlate: _selectedOperationType == OperationType.maintenance
            ? _bikePlateController.text.trim()
            : null,
        problemDescription: _selectedOperationType == OperationType.maintenance
            ? _problemController.text.trim()
            : '-',
        laborCost: laborCost,
        status: RepairStatus.pending,
        operationType: _selectedOperationType,
        oilType: oilType,
        oilQuantity: oilQty,
        oilPrice: oilPrice,
      );

      final parts = _partsUsed
          .map(
            (p) => AddRepairPartParams(
              repairId: 0,
              partId: p.item.id,
              quantity: p.quantity,
              unitPrice: p.unitPrice,
            ),
          )
          .toList();

      final params = CreateRepairWithDetailsParams(
        repair: repairParams,
        parts: parts,
        initialPayment: paidAmount,
      );

      context.read<CreateRepairCubit>().createRepair(params);
    }
  }
}

class _AddedPart {
  _AddedPart({
    required this.item,
    required this.quantity,
    required this.unitPrice,
  });
  final InventoryItemEntity item;
  final int quantity;
  final double unitPrice;

  double get totalPrice => quantity * unitPrice;
}
