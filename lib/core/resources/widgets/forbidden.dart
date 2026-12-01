import 'package:material_ui/material_ui.dart';

import '../colors/color_manger.dart';

class Forbidden extends StatelessWidget {
  const Forbidden({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return  Center(
      child: Padding(
        padding: EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock_outline, size: 48, color: ColorManger.primary),
            SizedBox(height: 12),
            Text(message),
          ],
        ),
      ),
    );
  }
}
