import 'package:material_ui/material_ui.dart';

import '../models/awareness_resource.dart';
import '../services/awareness_resource_repository.dart';

class AwarenessGuideScreen extends StatefulWidget {
  const AwarenessGuideScreen({super.key});

  @override
  State<AwarenessGuideScreen> createState() => _AwarenessGuideScreenState();
}

class _AwarenessGuideScreenState extends State<AwarenessGuideScreen> {
  final _repository = AwarenessResourceRepository();
  late Future<List<AwarenessResource>> _resources;
  AwarenessResourceCategory _selectedCategory = AwarenessResourceCategory.definitions;

  @override
  void initState() {
    super.initState();
    _resources = _repository.loadResources();
  }

  void _retry() => setState(() => _resources = _repository.loadResources());

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListView(padding: const EdgeInsets.fromLTRB(24, 24, 24, 36), children: [
      Text('Awareness Guide', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 5),
      Text('Definitions, rights, responsibilities, and practical guidance for using your tracker thoughtfully.',
          style: TextStyle(color: colors.onSurfaceVariant)),
      const SizedBox(height: 20),
      FutureBuilder<List<AwarenessResource>>(
        future: _resources,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()));
          }
          if (snapshot.hasError) {
            return Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Awareness resources could not be loaded.'),
              const SizedBox(height: 8),
              TextButton.icon(onPressed: _retry, icon: const Icon(Icons.refresh), label: const Text('Try again')),
            ])));
          }

          final resources = snapshot.data ?? const <AwarenessResource>[];
          final categoryResources = resources.where((resource) => resource.category == _selectedCategory).toList();
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Browse by topic', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: AwarenessResourceCategory.values.map((category) {
              final count = resources.where((resource) => resource.category == category).length;
              return ChoiceChip(
                label: Text('${category.label} ($count)'),
                selected: category == _selectedCategory,
                onSelected: (_) => setState(() => _selectedCategory = category),
              );
            }).toList()),
            const SizedBox(height: 18),
            _ResourceCategorySection(category: _selectedCategory, resources: categoryResources),
          ]);
        },
      ),
    ]);
  }
}

class _ResourceCategorySection extends StatelessWidget {
  const _ResourceCategorySection({required this.category, required this.resources});
  final AwarenessResourceCategory category;
  final List<AwarenessResource> resources;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(_categoryIcon(category), size: 19, color: const Color(0xFF416B57)),
            const SizedBox(width: 9),
            Text(category.label, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(width: 8),
            Text('${resources.length}', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ]),
          const SizedBox(height: 9),
          if (resources.isEmpty)
            const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('No resources in this category yet.')))
          else
            ...resources.map((resource) => _ResourceCard(resource: resource)),
        ]),
      );

  IconData _categoryIcon(AwarenessResourceCategory category) => switch (category) {
        AwarenessResourceCategory.definitions => Icons.menu_book_outlined,
        AwarenessResourceCategory.rights => Icons.verified_user_outlined,
        AwarenessResourceCategory.responsibilities => Icons.assignment_turned_in_outlined,
        AwarenessResourceCategory.guidance => Icons.lightbulb_outline_rounded,
      };
}

class _ResourceCard extends StatelessWidget {
  const _ResourceCard({required this.resource});
  final AwarenessResource resource;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final updated = '${resource.lastUpdated.year}-${resource.lastUpdated.month.toString().padLeft(2, '0')}-${resource.lastUpdated.day.toString().padLeft(2, '0')}';
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.fromLTRB(18, 16, 18, 6), child: Text(resource.title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700))),
        Padding(padding: const EdgeInsets.fromLTRB(18, 0, 18, 12), child: Text(resource.summary, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant, height: 1.5))),
        ExpansionTile(
          title: const Text('Detailed explanation'),
          childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
          children: [
            Align(alignment: Alignment.centerLeft, child: Text(resource.detailedExplanation, style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.55))),
            const SizedBox(height: 12),
            Align(alignment: Alignment.centerLeft, child: Wrap(spacing: 6, runSpacing: 4, children: resource.tags.map((tag) => Chip(label: Text(tag))).toList())),
            const SizedBox(height: 8),
            Align(alignment: Alignment.centerLeft, child: Text('Last updated $updated', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant))),
          ],
        ),
      ]),
    );
  }
}
