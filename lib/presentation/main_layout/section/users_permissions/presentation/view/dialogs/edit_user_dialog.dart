import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/resources/colors/color_manger.dart';
import '../../../../../../../core/resources/widgets/custom_text_formed_field.dart';
import '../../../data/model/app_user.dart';
import '../../view_model/users_permissions_view_model.dart';

class EditUserDialog extends StatefulWidget {
  const EditUserDialog({
    super.key,
    required this.user,
    required this.groupName,
  });

  final AppUser user;
  final String groupName;

  @override
  State<EditUserDialog> createState() => _EditUserDialogState();
}

class _EditUserDialogState extends State<EditUserDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _usernameCtrl;
  final _passwordCtrl = TextEditingController();

  late String? _groupName;
  bool _saving = false;

  UsersPermissionsCubit get _cubit => context.read<UsersPermissionsCubit>();

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.user.fullName);
    _usernameCtrl = TextEditingController(text: widget.user.username);
    _groupName = widget.groupName;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final groupName = _groupName;
    if (groupName == null) return;

    final groupId = _cubit.state.groupIdForName(groupName);
    if (groupId == null) return;

    setState(() => _saving = true);

    await _cubit.updateUser(
      id: widget.user.id.toString(),
      fullName: _nameCtrl.text,
      username: _usernameCtrl.text,
      groupId: groupId,
    );

    if (!mounted) return;
    if (_cubit.state.isError) {
      setState(() => _saving = false);
      return;
    }

    if (_passwordCtrl.text.isNotEmpty) {
      await _cubit.setPassword(
        id: widget.user.id.toString(),
        password: _passwordCtrl.text,
      );

      if (!mounted) return;
      if (_cubit.state.isError) {
        setState(() => _saving = false);
        return;
      }
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final groupNames = _cubit.state.groupNames;
    final selectedGroup = groupNames.contains(_groupName) ? _groupName : null;

    return AlertDialog(
      backgroundColor: ColorManger.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      title: const Text('تعديل المستخدم'),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomTextFormedField(
                  label: 'الاسم بالكامل',
                  controller: _nameCtrl,
                  validator: (value) =>
                  value == null || value.trim().isEmpty ? 'مطلوب' : null,
                ),
                const SizedBox(height: 12),
                CustomTextFormedField(
                  label: 'اسم المستخدم',
                  controller: _usernameCtrl,
                  validator: (value) => value == null ||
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
                  controller: _passwordCtrl,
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
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text('إلغاء', style: TextStyle(color: ColorManger.black)),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
              : const Text('حفظ'),
        ),
      ],
    );
  }
}