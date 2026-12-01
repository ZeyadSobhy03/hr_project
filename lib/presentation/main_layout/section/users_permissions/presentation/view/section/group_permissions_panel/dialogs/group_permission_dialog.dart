import 'package:material_ui/material_ui.dart';
import 'package:hr_project/core/resources/colors/color_manger.dart';
import 'package:hr_project/core/resources/widgets/custom_text_formed_field.dart';

import '../models/screen_permission.dart';
import '../widgets/permissions_matrix.dart';

Future<void> showGroupPermissionDialog({
  required BuildContext context,
  Map<String, dynamic>? group,
  required GroupPermissionsLoadCallback onLoadPermissions,
  required GroupPermissionsSaveCallback onSave,
  required bool isSaving,
}) async {
  final groupId = group?['id'] as String?;

  List<ScreenPermission> initialValues = [
    for (final (screen, label) in permissionScreens)
      ScreenPermission(screen: screen, label: label),
  ];

  // تحميل الصلاحيات المحفوظة عند التعديل
  if (groupId != null) {
    try {
      final saved = await onLoadPermissions(groupId);

      final savedMap = {
        for (final row in saved) row['screen'] as String: row,
      };

      initialValues = [
        for (final (screen, label) in permissionScreens)
          if (savedMap.containsKey(screen))
            ScreenPermission.fromMap(savedMap[screen]!, label: label)
          else
            ScreenPermission(screen: screen, label: label),
      ];
    } catch (_) {
      return;
    }
  }

  if (!context.mounted) return;

  await showDialog<void>(
    context: context,
    builder: (_) => _GroupPermissionDialog(
      groupId: groupId,
      initialName: group == null ? '' : group['name'] as String? ?? '',
      initialValues: initialValues,
      onSave: onSave,
    ),
  );
}

class _GroupPermissionDialog extends StatefulWidget {
  const _GroupPermissionDialog({
    required this.groupId,
    required this.initialName,
    required this.initialValues,
    required this.onSave,
  });

  final String? groupId;
  final String initialName;
  final List<ScreenPermission> initialValues;
  final GroupPermissionsSaveCallback onSave;

  @override
  State<_GroupPermissionDialog> createState() =>
      _GroupPermissionDialogState();
}

class _GroupPermissionDialogState extends State<_GroupPermissionDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late List<ScreenPermission> _values;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.initialName);
    _values = widget.initialValues;
  }

  @override
  void dispose() {
    // بيتنادى بعد ما الـ Dialog يتشال فعلاً (بعد أنيميشن الإغلاق)
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_values.any((p) => p.canView)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('حدد صلاحية عرض واحدة على الأقل')),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      await widget.onSave(
        groupId: widget.groupId,
        name: _nameCtrl.text.trim(),
        permissions: _values.map((p) => p.toMap()).toList(),
      );

      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) setState(() => _saving = false);
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: ColorManger.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      title: Text(widget.groupId == null ? 'إضافة مجموعة' : 'تعديل المجموعة'),
      content: SizedBox(
        width: 760,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomTextFormedField(
                  label: 'اسم المجموعة',
                  controller: _nameCtrl,
                  validator: (value) =>
                  (value == null || value.trim().isEmpty)
                      ? 'اكتب اسم المجموعة'
                      : null,
                ),
                const SizedBox(height: 16),
                const Text(
                  'حدد الشاشات والعمليات المتاحة لأعضاء المجموعة',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                PermissionsMatrix(
                  values: _values,
                  onChanged: (newValues) =>
                      setState(() => _values = newValues),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('إلغاء'),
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