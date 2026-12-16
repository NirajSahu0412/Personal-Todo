part of 'profile_bloc.dart';

enum ProfileStatus { idle, inProgress, success, failure }

class ProfileState extends Equatable {
  const ProfileState({this.status = ProfileStatus.idle, this.message, this.user});

  final ProfileStatus status;
  final String? message;

  /// Set only after the profile details were updated successfully.
  final AppUser? user;

  @override
  List<Object?> get props => [status, message, user];
}
