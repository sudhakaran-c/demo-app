import 'package:material_ui/material_ui.dart';

import '../models/awareness_resource.dart';

Future<List<String>?> showLinkResourcesDialog(
  BuildContext context, {
  required List<AwarenessResource> resources,
  List<String> selectedIds = const [],
}) => showDialog<List<String>>(
  context: context,
  builder: (_) =>
      LinkResourcesDialog(resources: resources, selectedIds: selectedIds),
);

class LinkResourcesDialog extends StatefulWidget {
  const LinkResourcesDialog({
    super.key,
    required this.resources,
    this.selectedIds = const [],
  });

  final List<AwarenessResource> resources;
  final List<String> selectedIds;

  @override
  State<LinkResourcesDialog> createState() => _LinkResourcesDialogState();
}

class _LinkResourcesDialogState extends State<LinkResourcesDialog> {
  late final Set<String> _selectedIds;

  @override
  void initState() {
    super.initState();
    final availableIds = widget.resources
        .map((resource) => resource.id)
        .toSet();
    _selectedIds = widget.selectedIds.where(availableIds.contains).toSet();
  }

  void _toggle(String id, bool selected) {
    setState(() {
      if (selected) {
        _selectedIds.add(id);
      } else {
        _selectedIds.remove(id);
      }
    });
  }

  void _save() {
    final selected = [
      for (final resource in widget.resources)
        if (_selectedIds.contains(resource.id)) resource.id,
    ];
    Navigator.of(context).pop(selected);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AlertDialog(
      key: const ValueKey('link-resources-dialog'),
      title: const Text('Link awareness resources'),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Choose Definitions, Rights, or Guidance items to attach to this record.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            if (widget.resources.isEmpty)
              Text(
                'No awareness resources are available to link.',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colors.onSurfaceVariant),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: widget.resources.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 4),
                  itemBuilder: (context, index) {
                    final resource = widget.resources[index];
                    return CheckboxListTile(
                      key: ValueKey('link-resource-${resource.id}'),
                      value: _selectedIds.contains(resource.id),
                      onChanged: (value) =>
                          _toggle(resource.id, value ?? false),
                      title: Text(
                        resource.title,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        '${resource.category.label} · ${resource.summary}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: colors.onSurfaceVariant),
                      ),
                      secondary: Icon(
                        _categoryIcon(resource.category),
                        color: colors.primary,
                      ),
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                    );
                  },
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const ValueKey('link-resources-cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const ValueKey('link-resources-save'),
          onPressed: _save,
          child: const Text('Save links'),
        ),
      ],
    );
  }
}

IconData _categoryIcon(AwarenessResourceCategory category) =>
    switch (category) {
      AwarenessResourceCategory.definitions => Icons.menu_book_outlined,
      AwarenessResourceCategory.rights => Icons.verified_user_outlined,
      AwarenessResourceCategory.responsibilities =>
        Icons.assignment_turned_in_outlined,
      AwarenessResourceCategory.guidance => Icons.lightbulb_outline_rounded,
    };
