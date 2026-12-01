import 'package:material_ui/material_ui.dart';
import 'package:hr_project/presentation/main_layout/section/attendance/data/model/attendance_models.dart';

class ExtraControls extends StatelessWidget {
  const ExtraControls({
    super.key,
    required this.r,
    required this.style,
    required this.onAbsent,
  });

  final DailyAttendanceRow r;
  final TextStyle style;
  final ValueChanged<DailyAttendanceRow> onAbsent;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.orange.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'يوم إضافي',
            style: style.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.orange.shade900,
            ),
          ),
        ),
        TextButton(onPressed: () => onAbsent(r), child:  Text('إلغاء')),
      ],
    );
  }
}
