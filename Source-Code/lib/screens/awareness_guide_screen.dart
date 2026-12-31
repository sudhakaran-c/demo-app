import 'package:material_ui/material_ui.dart';

class AwarenessGuideScreen extends StatelessWidget {
  const AwarenessGuideScreen({super.key});

  static const _guides = [
    (
      icon: Icons.flag_outlined,
      title: 'Choose a clear priority',
      body: 'Pick one meaningful outcome for today. A short, specific next step makes it easier to begin.',
      color: Color(0xFFE7F0EA),
    ),
    (
      icon: Icons.timer_outlined,
      title: 'Make room for focus',
      body: 'Group similar work together and leave a little breathing room between commitments.',
      color: Color(0xFFEEF0FA),
    ),
    (
      icon: Icons.visibility_outlined,
      title: 'Keep tasks actionable',
      body: 'Write tasks as a visible action. “Send the draft” is easier to act on than “project work.”',
      color: Color(0xFFFFF0E4),
    ),
    (
      icon: Icons.loop_rounded,
      title: 'Review and reset',
      body: 'At the end of the day, mark progress and move unfinished work to a realistic time.',
      color: Color(0xFFE8F2F2),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListView(padding: const EdgeInsets.fromLTRB(24, 24, 24, 36), children: [
      Text('Awareness Guide', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 5),
      Text('Small, thoughtful habits can make your plans easier to follow.', style: TextStyle(color: colors.onSurfaceVariant)),
      const SizedBox(height: 22),
      Card(
        color: colors.primaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.lightbulb_outline_rounded, color: colors.onPrimaryContainer, size: 26),
            const SizedBox(width: 16),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('A steadier way to work', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: colors.onPrimaryContainer, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text('Use your tracker to create clarity, not pressure. Choose a manageable plan and adjust it as the day changes.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.onPrimaryContainer, height: 1.5)),
            ])),
          ]),
        ),
      ),
      const SizedBox(height: 18),
      LayoutBuilder(builder: (context, constraints) {
        final columns = constraints.maxWidth > 760 ? 2 : 1;
        final width = (constraints.maxWidth - (columns - 1) * 14) / columns;
        return Wrap(spacing: 14, runSpacing: 14, children: _guides.map((guide) => SizedBox(
          width: width,
          child: Card(child: Padding(padding: const EdgeInsets.all(20), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: 43, height: 43, decoration: BoxDecoration(color: guide.color, borderRadius: BorderRadius.circular(13)), child: Icon(guide.icon, color: const Color(0xFF416B57))),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(guide.title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 7),
              Text(guide.body, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant, height: 1.5)),
            ])),
          ]))),
        )).toList());
      }),
    ]);
  }
}
