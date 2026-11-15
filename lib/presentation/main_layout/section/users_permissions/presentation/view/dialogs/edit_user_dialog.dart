import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/resources/colors/color_manger.dart';
import '../../../../../../../core/resources/widgets/custom_text_formed_field.dart';
import '../../../data/model/app_user.dart';
import '../../view_model/users_permissions_view_model.dart';

class EditUserDialog extends StatefulWidget {
  const EditUserDialog({
    super.key,
    required this.user,
    required this.formKey,
    required this.nameCtrl,
    required this.usernameCtrl,
    required this.passwordCtrl,
    required this.groupName,
  });

  final AppUser user;
  final GlobalKey<FormState> formKey;
  final TextEditingController nameCtrl;
  final TextEditingController usernameCtrl;
  final TextEditingController passwordCtrl;
  final String groupName;

  @override
  State<EditUserDialog> createState() => _EditUserDialogState();
}

class _EditUserDialogState extends State<EditUserDialog> {
  late String? _groupName;

  UsersPermissionsCubit get _cubit =>
      context.read<UsersPermissionsCubit>();

  @override
  void initState() {
    super.initState();
    _groupName = widget.groupName;
  }

  Future<void> _save() async {
    if (!(widget.formKey.currentState?.validate() ?? false)) return;

    final groupName = _groupName;
    if (groupName == null) return;

    final groupId = _cubit.state.groupIdForName(groupName);
    if (groupId == null) return;

    await _cubit.updateUser(
      id: widget.user.id.toString(),
      fullName: widget.nameCtrl.text,
      username: widget.usernameCtrl.text,
      groupId: groupId,
    );

    if (!mounted || _cubit.state.isError) return;

    if (widget.passwordCtrl.text.isNotEmpty) {
      await _cubit.setPassword(
        id: widget.user.id.toString(),
        password: widget.passwordCtrl.text,
      );

      if (!mounted || _cubit.state.isError) return;
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final groupNames = _cubit.state.groupNames;
    final selectedGroup =
    groupNames.contains(_groupName) ? _groupName : null;

    return AlertDialog(
      backgroundColor: ColorManger.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      title: const Text('تعديل المستخدم'),
      content: SizedBox(
        width: 440,
        child: Form(
          key: widget.formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextFormedField(
                label: 'الاسم بالكامل',
                controller: widget.nameCtrl,
                validator: (value) =>
                value == null || value.trim().isEmpty ? 'مطلوب' : null,
              ),
              const SizedBox(height: 12),
              CustomTextFormedField(
                label: 'اسم المستخدم',
                controller: widget.usernameCtrl,
                validator: (value) =>
                value == null ||
                    !RegExp(r'^[A-Za-z0-9_.-]{3,30}$')
                        .hasMatch(value.trim())
                    ? '3-30 حرفًا إنجليزيًا أو رقمًا أو (_ . -)'
                    : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                dropdownColor: ColorManger.white,
                decoration: const InputDecoration(labelText: 'المجموعة'),
                initialValue: selectedGroup,
                items: [
                  for (final name in groupNames)
                    DropdownMenuItem(value: name, child: Text(name)),
                ],
                onChanged: (value) => setState(() => _groupName = value),
                validator: (value) => value == null ? 'اختر مجموعة' : null,
              ),
              const SizedBox(height: 12),
              CustomTextFormedField(
                label: 'كلمة مرور جديدة (اختياري)',
                controller: widget.passwordCtrl,
                isPassword: true,
                validator: (value) =>
                value != null && value.isNotEmpty && value.length < 8
                    ? 'كلمة المرور يجب ألا تقل عن 8 أحرف'
                    : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('إلغاء', style: TextStyle(color: ColorManger.black)),
        ),
        FilledButton(
          onPressed: _save,
          child: const Text('حفظ'),
        ),
      ],
    );
  }
}