import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warshaty/core/l10n/l10n_extension.dart';
import 'package:warshaty/core/widgets/snackbar_helper.dart';
import 'package:warshaty/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:warshaty/app/route_paths.dart';

class DeleteDataDialog extends StatefulWidget {
  const DeleteDataDialog({super.key});

  @override
  State<DeleteDataDialog> createState() => _DeleteDataDialogState();
}

class _DeleteDataDialogState extends State<DeleteDataDialog> {
  final _controller = TextEditingController();
  bool _isDeleting = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDelete() async {
    final l10n = context.l10n;
    if (_controller.text != l10n.deleteWord) {
      // Wrong confirmation, ignore or show error
      return;
    }

    setState(() {
      _isDeleting = true;
    });

    try {
      await context.read<SettingsCubit>().deleteAllWorkshopData();
      if (!mounted) return;

      setState(() {
        _isDeleting = false;
      });

      Navigator.pop(context); // Close dialog
      SnackbarHelper.showSuccess(context, l10n.deleteSuccess);

      // Reset navigation state to root which forces cubits to reload
      context.go(RoutePaths.dashboard);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isDeleting = false;
      });
      Navigator.pop(context);
      SnackbarHelper.showError(context, l10n.deleteFailure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(
        l10n.deleteAllWorkshopData,
        style: TextStyle(
          fontSize: 18.sp,
          fontWeight: FontWeight.bold,
          color: Colors.red,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.deleteWorkshopDataWarning,
            style: TextStyle(fontSize: 14.sp),
          ),
          SizedBox(height: 16.h),
          Text(
            l10n.deleteWorkshopDataConfirm(l10n.deleteWord),
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8.h),
          TextField(
            controller: _controller,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              hintText: l10n.deleteWord,
            ),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isDeleting ? null : () => Navigator.pop(context),
          child: Text(l10n.cancel, style: TextStyle(fontSize: 14.sp)),
        ),
        ElevatedButton(
          onPressed: (_controller.text == l10n.deleteWord && !_isDeleting)
              ? _onDelete
              : null,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          child: _isDeleting
              ? SizedBox(
                  width: 16.w,
                  height: 16.w,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(
                  l10n.confirmDelete,
                  style: TextStyle(fontSize: 14.sp, color: Colors.white),
                ),
        ),
      ],
    );
  }
}
