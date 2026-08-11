import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warshaty/features/repairs/domain/usecases/repair_usecases.dart';
import 'package:warshaty/features/repairs/presentation/cubit/create_repair_state.dart';

class CreateRepairCubit extends Cubit<CreateRepairState> {
  CreateRepairCubit({
    required this.createRepairWithDetails,
  }) : super(CreateRepairInitial());

  final CreateRepairWithDetails createRepairWithDetails;

  Future<void> createRepair(CreateRepairWithDetailsParams params) async {
    emit(CreateRepairLoading());
    final result = await createRepairWithDetails(params);
    result.fold(
      (failure) => emit(CreateRepairError(failure.message)),
      (id) => emit(CreateRepairSuccess(id)),
    );
  }
}
