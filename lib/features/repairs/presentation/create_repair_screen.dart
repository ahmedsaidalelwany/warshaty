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
import 'package:warshaty/features/customers/domain/entities/customer_entity.dart';
import 'package:warshaty/features/customers/presentation/cubit/customers_cubit.dart';
import 'package:warshaty/features/customers/presentation/cubit/customers_state.dart';
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';
import 'package:warshaty/features/inventory/presentation/cubit/inventory_cubit.dart';
import 'package:warshaty/features/inventory/presentation/cubit/inventory_state.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_status.dart';
import 'package:warshaty/features/repairs/domain/usecases/repair_usecases.dart';
import 'package:warshaty/features/repairs/presentation/cubit/create_repair_cubit.dart';
import 'package:warshaty/features/repairs/presentation/cubit/create_repair_state.dart';

class CreateRepairScreen extends StatefulWidget {

  const CreateRepairScreen({super.key, this.initialTab = 0, this.initialCustomerId});
  final int initialTab;
  final int? initialCustomerId;

  @override
  State<CreateRepairScreen> createState() => _CreateRepairScreenState();
}

class _CreateRepairScreenState extends State<CreateRepairScreen> with SingleTickerProviderStateMixin {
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

  // Customer Form State
  final _custNameController = TextEditingController();
  final _custPhoneController = TextEditingController();
  final _custAddressController = TextEditingController();
  final _custNotesController = TextEditingController();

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
    _paidAmountController.dispose();
    _custNameController.dispose();
    _custPhoneController.dispose();
    _custAddressController.dispose();
    _custNotesController.dispose();
    super.dispose();
  }

  double get _partsTotalCost {
    return _partsUsed.fold<double>(0, (sum, item) => sum + item.totalPrice);
  }

  double get _grandTotal {
    final labor = double.tryParse(_laborCostController.text.trim()) ?? 0.0;
    return _partsTotalCost + labor;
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
                            // Customer Selection Header Row
                            _buildCustomerSelectorRow(context),

                            SizedBox(height: 16.h),

                            // Motorcycle Info Card
                            AppTextField(
                              label: l10n.bikeModel,
                              controller: _bikeModelController,
                              prefixIcon: Icons.two_wheeler_outlined,
                              validator: (val) => val == null || val.trim().isEmpty ? l10n.requiredField : null,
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
                              validator: (val) => val == null || val.trim().isEmpty ? l10n.requiredField : null,
                            ),

                            SizedBox(height: 20.h),

                            // Used Parts Section
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    l10n.usedParts,
                                    style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: _showAddPartDialog,
                                  icon: Icon(Icons.add_rounded, size: 20.sp),
                                  label: Text(l10n.addPartToRepair, style: TextStyle(fontSize: 14.sp)),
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
                                      style: TextStyle(color: Theme.of(context).disabledColor, fontSize: 13.sp),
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
                                    title: Text(part.item.name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15.sp)),
                                    subtitle: Text('${part.quantity} x ${part.unitPrice.toStringAsFixed(0)} ${l10n.currency}', style: TextStyle(fontSize: 13.sp)),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          '${part.totalPrice.toStringAsFixed(0)} ${l10n.currency}',
                                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp),
                                        ),
                                        IconButton(
                                          icon: Icon(Icons.close, size: 20.sp, color: Theme.of(context).colorScheme.error),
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

                            // Cost Calculations Card
                            AppCard(
                              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
                              child: Column(
                                children: [
                                  AppTextField(
                                    label: l10n.laborCost,
                                    controller: _laborCostController,
                                    keyboardType: TextInputType.number,
                                    onChanged: (_) => setState(() {}),
                                    validator: (val) => val == null || double.tryParse(val) == null ? l10n.invalidNumber : null,
                                  ),
                                  SizedBox(height: 12.h),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(l10n.partsCost, style: TextStyle(fontSize: 14.sp)),
                                      Text('${_partsTotalCost.toStringAsFixed(0)} ${l10n.currency}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp)),
                                    ],
                                  ),
                                  Divider(height: 16.h),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(l10n.totalCost, style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                                      Text(
                                        '${_grandTotal.toStringAsFixed(0)} ${l10n.currency}',
                                        style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: 16.h),

                            // Initial Payment
                            AppTextField(
                              label: l10n.paidAmount,
                              controller: _paidAmountController,
                              keyboardType: TextInputType.number,
                              prefixIcon: Icons.payments_outlined,
                              validator: (val) => val == null || double.tryParse(val) == null ? l10n.invalidNumber : null,
                            ),

                            SizedBox(height: 24.h),

                            // Save Work Order Button
                            SizedBox(
                              width: double.infinity,
                              child: AppButton(
                                text: l10n.save,
                                icon: Icons.check_circle_rounded,
                                onPressed: state is CreateRepairLoading ? null : _saveRepair,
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

            // Tab 1: Customer Creation Form
            SingleChildScrollView(
              padding: padding,
              child: Form(
                key: _customerFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.addCustomerTitle,
                      style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 16.h),
                    AppTextField(
                      label: l10n.customerName,
                      controller: _custNameController,
                      prefixIcon: Icons.person_outlined,
                      validator: (val) => val == null || val.trim().isEmpty ? l10n.requiredField : null,
                    ),
                    AppTextField(
                      label: l10n.phone,
                      controller: _custPhoneController,
                      keyboardType: TextInputType.phone,
                      prefixIcon: Icons.phone_outlined,
                      validator: (val) => val == null || val.trim().isEmpty ? l10n.requiredField : null,
                    ),
                    AppTextField(
                      label: l10n.address,
                      controller: _custAddressController,
                      prefixIcon: Icons.location_on_outlined,
                    ),
                    AppTextField(
                      label: l10n.notes,
                      controller: _custNotesController,
                      prefixIcon: Icons.notes_outlined,
                    ),
                    SizedBox(height: 24.h),
                    SizedBox(
                      width: double.infinity,
                      child: AppButton(
                        text: l10n.save,
                        icon: Icons.person_add_rounded,
                        onPressed: _saveCustomerAndReturn,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerSelectorRow(BuildContext context) {
    final l10n = context.l10n;

    return Row(
      children: [
        Expanded(
          child: BlocBuilder<CustomersCubit, CustomersState>(
            builder: (context, state) {
              if (state is CustomersLoading || state is CustomersInitial) {
                return const LinearProgressIndicator();
              } else if (state is CustomersError) {
                return Text('Error: ${state.message}', style: TextStyle(fontSize: 14.sp));
              } else if (state is CustomersLoaded) {
                final customers = state.customers;
                return DropdownButtonFormField<int>(
                  initialValue: _selectedCustomerId,
                  decoration: InputDecoration(
                    labelText: l10n.selectCustomer,
                    prefixIcon: Icon(Icons.person_outlined, size: 20.sp),
                  ),
                  items: customers.map((c) {
                    return DropdownMenuItem<int>(
                      value: c.id,
                      child: Text('${c.name} (${c.phone})', style: TextStyle(fontSize: 14.sp)),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedCustomerId = val;
                    });
                  },
                  validator: (val) => val == null ? l10n.requiredField : null,
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
        SizedBox(width: 8.w),
        IconButton.filled(
          style: IconButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
            padding: EdgeInsets.all(14.w),
          ),
          icon: Icon(Icons.add_rounded, color: Colors.white, size: 20.sp),
          tooltip: l10n.addCustomerQuick,
          onPressed: () {
            _tabController.animateTo(1);
          },
        ),
      ],
    );
  }

  Future<void> _saveCustomerAndReturn() async {
    final l10n = context.l10n;
    if (_customerFormKey.currentState?.validate() ?? false) {
      final params = CustomerParams(
        name: _custNameController.text.trim(),
        phone: _custPhoneController.text.trim(),
        address: _custAddressController.text.trim(),
        notes: _custNotesController.text.trim(),
      );
      
      // We don't have a direct way to get the ID back purely from the Cubit unless we modify it,
      // but we can call the addCustomer usecase via cubit. 
      // The user asked for clean architecture Cubit flow.
      context.read<CustomersCubit>().add(params);

      _custNameController.clear();
      _custPhoneController.clear();
      _custAddressController.clear();
      _custNotesController.clear();

      // Switch back to Work Order tab
      _tabController.animateTo(0);

      if (mounted) {
        SnackbarHelper.showSuccess(context, l10n.success);
      }
    }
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

    var selectedItem = items.first;
    final qtyController = TextEditingController(text: '1');
    final priceController = TextEditingController(text: selectedItem.sellingPrice.toString());
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: Text(l10n.addPartToRepair, style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold)),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<InventoryItemEntity>(
                      initialValue: selectedItem,
                      decoration: InputDecoration(labelText: l10n.selectPart),
                      items: items.map((item) {
                        return DropdownMenuItem<InventoryItemEntity>(
                          value: item,
                          child: Text('${item.name} (${item.quantity} in stock)', style: TextStyle(fontSize: 14.sp)),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedItem = val;
                            priceController.text = val.sellingPrice.toString();
                          });
                        }
                      },
                    ),
                    SizedBox(height: 12.h),
                    AppTextField(
                      label: l10n.quantity,
                      controller: qtyController,
                      keyboardType: TextInputType.number,
                      validator: (val) {
                        if (val == null || int.tryParse(val) == null) return l10n.invalidNumber;
                        final qty = int.parse(val);
                        if (qty <= 0 || qty > selectedItem.quantity) return l10n.insufficientStock;
                        return null;
                      },
                    ),
                    AppTextField(
                      label: l10n.unitPrice,
                      controller: priceController,
                      keyboardType: TextInputType.number,
                      validator: (val) => val == null || double.tryParse(val) == null ? l10n.invalidNumber : null,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(l10n.cancel, style: TextStyle(fontSize: 14.sp)),
                ),
                AppButton(
                  text: l10n.add,
                  onPressed: () {
                    if (formKey.currentState?.validate() ?? false) {
                      final qty = int.parse(qtyController.text.trim());
                      final price = double.parse(priceController.text.trim());

                      setState(() {
                        _partsUsed.add(_AddedPart(
                          item: selectedItem,
                          quantity: qty,
                          unitPrice: price,
                        ));
                      });
                      Navigator.pop(ctx);
                    }
                  },
                ),
              ],
            );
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

      final laborCost = double.parse(_laborCostController.text.trim());
      final partsCost = _partsTotalCost;
      final totalCost = partsCost + laborCost;
      final paidAmount = double.parse(_paidAmountController.text.trim()).clamp(0.0, totalCost);

      final repairParams = RepairParams(
        customerId: _selectedCustomerId!,
        bikeModel: _bikeModelController.text.trim(),
        bikePlate: _bikePlateController.text.trim(),
        problemDescription: _problemController.text.trim(),
        laborCost: laborCost,
        status: RepairStatus.pending,
      );

      final parts = _partsUsed.map((p) => AddRepairPartParams(
        repairId: 0, 
        partId: p.item.id,
        quantity: p.quantity,
        unitPrice: p.unitPrice,
      )).toList();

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
