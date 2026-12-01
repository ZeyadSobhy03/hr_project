import 'package:material_ui/material_ui.dart';

import '../../../../../../../core/resources/colors/color_manger.dart';
import '../../../data/model/app_user.dart';

class DeleteUserDialog extends StatelessWidget {
  const DeleteUserDialog({
    super.key,
    required this.user,
  });

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      backgroundColor: ColorManger.white,
      title: const Text('حذف المستخدم'),
      content: Text('هل تريد حذف حساب ${user.fullName} نهائيًا؟'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(
            'إلغاء',
            style: TextStyle(color: ColorManger.primary),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text(
            'حذف',
            style: TextStyle(color: Colors.red),
          ),
        ),
      ],
    );
  }
}