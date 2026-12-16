import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../blocs/profile/profile_bloc.dart';
import '../../core/validators.dart';
import '../widgets/password_field.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<ProfileBloc>().add(ProfilePasswordChangeRequested(
          currentPassword: _current.text,
          newPassword: _new.text,
        ));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileBloc, ProfileState>(
      listenWhen: (p, c) => p.status != c.status && c.status == ProfileStatus.success,
      listener: (context, _) {
        if (context.canPop()) context.pop();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Change password')),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                PasswordField(
                  controller: _current,
                  label: 'Current password',
                  textInputAction: TextInputAction.next,
                  validator: (v) => Validators.required(v, 'Current password'),
                ),
                const SizedBox(height: 16),
                PasswordField(
                  controller: _new,
                  label: 'New password',
                  textInputAction: TextInputAction.next,
                  validator: Validators.newPassword,
                ),
                const SizedBox(height: 16),
                PasswordField(
                  controller: _confirm,
                  label: 'Confirm new password',
                  textInputAction: TextInputAction.done,
                  onSubmitted: _submit,
                  validator: (v) => v != _new.text ? 'Passwords do not match' : null,
                ),
                const SizedBox(height: 24),
                BlocBuilder<ProfileBloc, ProfileState>(
                  buildWhen: (p, c) => p.status != c.status,
                  builder: (context, state) => FilledButton(
                    onPressed: state.status == ProfileStatus.inProgress ? null : _submit,
                    child: state.status == ProfileStatus.inProgress
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Update password'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
