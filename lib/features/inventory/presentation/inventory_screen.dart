import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:warshaty/core/di/injection_container.dart';
import 'package:warshaty/core/l10n/l10n_extension.dart';
import 'package:warshaty/core/utils/responsive.dart';
import 'package:warshaty/core/widgets/app_card.dart';
import 'package:warshaty/core/widgets/app_text_field.dart';
import 'package:warshaty/core/widgets/snackbar_helper.dart';
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';
import 'package:warshaty/features/inventory/domain/usecases/find_inventory_item_by_barcode.dart';
import 'package:warshaty/features/inventory/presentation/cubit/inventory_cubit.dart';
import 'package:warshaty/features/inventory/presentation/cubit/inventory_state.dart';
import 'package:warshaty/features/inventory/presentation/screens/barcode_scanner_screen.dart';
import 'package:warshaty/features/inventory/presentation/widgets/add_inventory_dialog.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isTablet = Responsive.isTablet(context);
    final padding = Responsive.pagePadding(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.inventory)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddInventoryDialog(context),
        icon: Icon(Icons.add, size: 22.sp),
        label: Text(
          l10n.addPartTitle,
          style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: padding,
          child: Column(
            children: [
              // Search Bar
              AppTextField(
                label: '',
                hint: l10n.searchInventory,
                controller: _searchController,
                prefixIcon: Icons.search_rounded,
                onChanged: (val) {
                  context.read<InventoryCubit>().search(val);
                },
                suffixIcon: IconButton(
                  icon: const Icon(Icons.qr_code_scanner),
                  onPressed: () async {
                    final result = await Navigator.of(context).push<String>(
                      MaterialPageRoute(
                        builder: (_) => const BarcodeScannerScreen(),
                      ),
                    );
                    if (result != null) {
                      final findUseCase = sl<FindInventoryItemByBarcode>();
                      final itemResult = await findUseCase(result);
                      if (context.mounted) {
                        itemResult.fold(
                          (l) => SnackbarHelper.showError(
                            context,
                            'Barcode not found',
                          ),
                          (item) {
                            if (item != null) {
                              showAddInventoryDialog(context, existing: item);
                            } else {
                              SnackbarHelper.showError(
                                context,
                                'Barcode not found',
                              );
                            }
                          },
                        );
                      }
                    }
                  },
                ),
              ),
              SizedBox(height: 16.h),

              // Parts List / Grid
              Expanded(
                child: BlocConsumer<InventoryCubit, InventoryState>(
                  listener: (context, state) {
                    if (state is InventoryError) {
                      SnackbarHelper.showError(context, state.message);
                    } else if (state is InventoryOperationSuccess) {
                      SnackbarHelper.showSuccess(context, state.message);
                    }
                  },
                  builder: (context, state) {
                    if (state is InventoryLoading) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (state is InventoryError) {
                      return Center(
                        child: Text(
                          context.l10n.errorMessage(state.message),
                          style: TextStyle(fontSize: 14.sp),
                        ),
                      );
                    } else if (state is InventoryLoaded) {
                      final filtered = state.items;

                      if (filtered.isEmpty) {
                        return Center(
                          child: Text(
                            l10n.noInventory,
                            style: TextStyle(
                              color: Theme.of(context).disabledColor,
                              fontSize: 14.sp,
                            ),
                          ),
                        );
                      }

                      if (isTablet) {
                        return GridView.builder(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 2.8,
                                crossAxisSpacing: 12.w,
                                mainAxisSpacing: 12.h,
                              ),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            return _buildInventoryCard(
                              context,
                              filtered[index],
                            );
                          },
                        );
                      }

                      return ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          return _buildInventoryCard(context, filtered[index]);
                        },
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInventoryCard(BuildContext context, InventoryItemEntity item) {
    final l10n = context.l10n;

    return AppCard(
      onTap: () => showAddInventoryDialog(context, existing: item),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(
          item.name,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15.sp),
        ),
        subtitle: Text(
          '${l10n.sellingPrice}: ${item.sellingPrice.toStringAsFixed(0)} ${l10n.currency} | ${l10n.currentStock}: ${item.quantity}',
          style: TextStyle(fontSize: 13.sp),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (item.isLowStock)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  l10n.lowStockWarning,
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            IconButton(
              icon: Icon(
                Icons.edit_outlined,
                size: 20.sp,
                color: Theme.of(context).colorScheme.primary,
              ),
              onPressed: () => showAddInventoryDialog(context, existing: item),
            ),
          ],
        ),
      ),
    );
  }
}
