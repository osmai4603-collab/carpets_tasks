import 'package:bloc/bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/donor_entity.dart';
import '../../domain/usecases/donor_usecases.dart';
import 'donors_state.dart';

class DonorsCubit extends Cubit<DonorsState> {
  final GetDonorsUseCase getDonorsUseCase;
  final AddDonorUseCase addDonorUseCase;
  final UpdateDonorUseCase updateDonorUseCase;
  final DeleteDonorUseCase deleteDonorUseCase;

  DonorsCubit({
    required this.getDonorsUseCase,
    required this.addDonorUseCase,
    required this.updateDonorUseCase,
    required this.deleteDonorUseCase,
  }) : super(DonorsInitial());

  Future<void> fetchDonors() async {
    emit(DonorsLoading());
    final failureOrDonors = await getDonorsUseCase(NoParams());
    failureOrDonors.fold(
      (failure) => emit(DonorsError(message: failure.message)),
      (donors) => emit(DonorsLoaded(donors: donors)),
    );
  }

  Future<void> addDonor(DonorEntity donor) async {
    emit(DonorsLoading());
    final failureOrId = await addDonorUseCase(donor);
    failureOrId.fold(
      (failure) => emit(DonorsError(message: failure.message)),
      (_) {
        emit(const DonorActionSuccess(message: 'Donor added successfully'));
        fetchDonors();
      },
    );
  }

  Future<void> updateDonor(DonorEntity donor) async {
    emit(DonorsLoading());
    final failureOrUnit = await updateDonorUseCase(donor);
    failureOrUnit.fold(
      (failure) => emit(DonorsError(message: failure.message)),
      (_) {
        emit(const DonorActionSuccess(message: 'Donor updated successfully'));
        fetchDonors();
      },
    );
  }

  Future<void> deleteDonor(int id) async {
    emit(DonorsLoading());
    final failureOrUnit = await deleteDonorUseCase(id);
    failureOrUnit.fold(
      (failure) => emit(DonorsError(message: failure.message)),
      (_) {
        emit(const DonorActionSuccess(message: 'Donor deleted successfully'));
        fetchDonors();
      },
    );
  }
}
