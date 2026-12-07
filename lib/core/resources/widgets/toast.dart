import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:material_ui/material_ui.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hr_project/core/resources/colors/color_manger.dart';
import 'package:hr_project/core/resources/widgets/custom_snack_bar.dart';

void toast(String message, {bool isError = false, BuildContext? context}) {
  // Toast only on the native Android and iOS apps, SnackBar everywhere else
  final bool useSnackBar =
      kIsWeb ||
          (defaultTargetPlatform != TargetPlatform.android &&
              defaultTargetPlatform != TargetPlatform.iOS);

  final Color color = isError ? ColorManger.error : ColorManger.primary;

  if (useSnackBar && context != null && context.mounted) {
    CustomSnackBar.show(
      context: context,
      message: message,
      backgroundColor: color,
    );
  } else {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: color,
      textColor: ColorManger.white,
      fontSize: 14,
    );
  }
}