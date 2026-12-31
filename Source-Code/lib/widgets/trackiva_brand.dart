import 'package:material_ui/material_ui.dart';

class TrackivaBrand extends StatelessWidget {
  const TrackivaBrand({super.key, this.compact = false});
  final bool compact;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: compact ? 34 : 42,
          height: compact ? 34 : 42,
          decoration: BoxDecoration(color: const Color(0xFF416B57), borderRadius: BorderRadius.circular(compact ? 10 : 13)),
          child: Icon(Icons.route_rounded, color: Colors.white, size: compact ? 19 : 23),
        ),
        const SizedBox(width: 10),
        Text('Trackiva', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -.5)),
      ]);
}
