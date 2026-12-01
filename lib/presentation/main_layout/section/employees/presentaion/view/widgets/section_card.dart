import 'package:material_ui/material_ui.dart';

import '../../../../../../../core/resources/colors/color_manger.dart';

class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.title,
    required this.rows,
    this.breakpoint = 600,
  });

  final String title;
  final List<List<Widget>> rows;

  final double breakpoint;

  bool _isEmpty(Widget w) =>
      w is SizedBox && w.width == 0 && w.height == 0 && w.child == null;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= breakpoint;
        final padding = isWide ? 20.0 : 14.0;
        final gap = isWide ? 20.0 : 0.0;

        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(padding),
          decoration: BoxDecoration(
            color: ColorManger.card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ColorManger.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: isWide ? 17 : 15,
                  fontWeight: FontWeight.w700,
                  color: ColorManger.textPrimary,
                ),
              ),
              SizedBox(height: isWide ? 20 : 14),
              if (isWide)
                for (final row in rows) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < row.length; i++) ...[
                        if (i > 0) SizedBox(width: gap),
                        Expanded(child: row[i]),
                      ],
                    ],
                  ),
                  const SizedBox(height: 18),
                ]
              else
                for (final field
                    in rows.expand((r) => r).where((w) => !_isEmpty(w))) ...[
                  field,
                  const SizedBox(height: 14),
                ],
            ],
          ),
        );
      },
    );
  }
}
