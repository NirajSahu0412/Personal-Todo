import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api_exception.dart';
import '../../data/models/user.dart';
import '../../data/repositories/auth_repository.dart';

part 'profile_event.dart';
part 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc(this._repo) : super(const ProfileState()) {
    on<ProfileUpdateRequested>(_onUpdate);
    on<ProfilePasswordChangeRequested>(_onPasswordChange);
  }

  final AuthRepository _repo;

  Future<void> _onUpdate(ProfileUpdateRequested event, Emitter<ProfileState> emit) async {
    emit(const ProfileState(status: ProfileStatus.inProgress));
    try {
      final user = await _repo.updateProfile(name: event.name, phone: event.phone);
      emit(ProfileState(status: ProfileStatus.success, message: 'Profile updated', user: user));
    } on ApiException catch (e) {
      emit(ProfileState(status: ProfileStatus.failure, message: e.message));
    }
  }

  Future<void> _onPasswordChange(
    ProfilePasswordChangeRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(const ProfileState(status: ProfileStatus.inProgress));
    try {
      await _repo.changePassword(
        currentPassword: event.currentPassword,
        newPassword: event.newPassword,
      );
      emit(const ProfileState(status: ProfileStatus.success, message: 'Password changed'));
    } on ApiException catch (e) {
      emit(ProfileState(status: ProfileStatus.failure, message: e.message));
    }
  }
}
