import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../domain/entities/inventory_item.dart';
import 'providers/inventory_providers.dart';
import 'widgets/add_inventory_dialog.dart';

class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key});

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final inventoryAsync = ref.watch(inventoryStreamProvider);
    final isTablet = Responsive.isTablet(context);
    final padding = Responsive.pagePadding(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.inventory),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddInventoryDialog(context, ref),
        icon: Icon(Icons.add, size: 22.sp),
        label: Text(l10n.addPartTitle, style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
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
                  setState(() {
                    _searchQuery = val.trim().toLowerCase();
                  });
                },
              ),
              SizedBox(height: 16.h),

              // Parts List / Grid
              Expanded(
                child: inventoryAsync.when(
                  data: (items) {
                    final filtered = items.where((item) {
                      return item.name.toLowerCase().contains(_searchQuery) ||
                          (item.partNumber != null && item.partNumber!.toLowerCase().contains(_searchQuery));
                    }).toList();

                    if (filtered.isEmpty) {
                      return Center(
                        child: Text(
                          l10n.noInventory,
                          style: TextStyle(color: Theme.of(context).disabledColor, fontSize: 14.sp),
                        ),
                      );
                    }

                    if (isTablet) {
                      return GridView.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 2.8,
                          crossAxisSpacing: 12.w,
                          mainAxisSpacing: 12.h,
                        ),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          return _buildInventoryCard(context, ref, filtered[index]);
                        },
                      );
                    }

                    return ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        return _buildInventoryCard(context, ref, filtered[index]);
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, stack) => Center(child: Text('Error: $err', style: TextStyle(fontSize: 14.sp))),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInventoryCard(BuildContext context, WidgetRef ref, InventoryItemEntity item) {
    final l10n = context.l10n;
    
    return AppCard(
      onTap: () => showAddInventoryDialog(context, ref, item),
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
                  color: Theme.of(context).colorScheme.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  l10n.lowStockWarning,
                  style: TextStyle(fontSize: 10.sp, color: Theme.of(context).colorScheme.error, fontWeight: FontWeight.bold),
                ),
              ),
            IconButton(
              icon: Icon(Icons.edit_outlined, size: 20.sp, color: Theme.of(context).colorScheme.primary),
              onPressed: () => showAddInventoryDialog(context, ref, item),
            ),
          ],
        ),
      ),
    );
  }
}
