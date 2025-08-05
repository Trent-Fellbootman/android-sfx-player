import 'package:flutter/material.dart';
import 'dart:io';
import '../models/sfx_item.dart';

class SfxGallery extends StatelessWidget {
  final List<SfxItem> sfxItems;
  final SfxItem? selectedSfx;
  final Function(SfxItem) onSfxSelected;
  final Function(String) onSfxDeleted;
  final Function(SfxItem) onSfxEdit;

  const SfxGallery({
    super.key,
    required this.sfxItems,
    required this.selectedSfx,
    required this.onSfxSelected,
    required this.onSfxDeleted,
    required this.onSfxEdit,
  });

  @override
  Widget build(BuildContext context) {
    if (sfxItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.music_note_outlined,
              size: 80,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'No SFX items yet',
              style: TextStyle(
                fontSize: 18,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap the + button to add your first SFX',
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.8,
      ),
      itemCount: sfxItems.length,
      itemBuilder: (context, index) {
        final sfx = sfxItems[index];
        final isSelected = selectedSfx?.id == sfx.id;

        return SfxCard(
          sfx: sfx,
          isSelected: isSelected,
          onTap: () => onSfxSelected(sfx),
          onDelete: () => onSfxDeleted(sfx.id),
          onEdit: () => onSfxEdit(sfx),
        );
      },
    );
  }
}

class SfxCard extends StatelessWidget {
  final SfxItem sfx;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const SfxCard({
    super.key,
    required this.sfx,
    required this.isSelected,
    required this.onTap,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: isSelected
              ? Theme.of(context).highlightColor.withValues(alpha: 0.1)
              : Colors.transparent,
          border: Border.all(
            color: isSelected
                ? Theme.of(context).highlightColor
                : Colors.transparent,
            width: isSelected ? 3 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Theme.of(
                      context,
                    ).highlightColor.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Theme.of(context).shadowColor.withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Image section
              Expanded(
                flex: 3,
                child: Container(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child:
                      sfx.imagePath != null && File(sfx.imagePath!).existsSync()
                      ? Image.file(File(sfx.imagePath!), fit: BoxFit.contain)
                      : Icon(
                          Icons.music_note,
                          size: 40,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                ),
              ),
              // Info section
              Expanded(
                flex: 2,
                child: Container(
                  color: Theme.of(context).colorScheme.surface,
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name and action buttons
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              sfx.name,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          GestureDetector(
                            onTap: onEdit,
                            child: const Icon(
                              Icons.edit_outlined,
                              size: 16,
                              color: Colors.blue,
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: onDelete,
                            child: const Icon(
                              Icons.delete_outline,
                              size: 16,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      // Light FX indicator
                      if (sfx.hasLightFx)
                        Row(
                          children: [
                            const Icon(
                              Icons.flash_on,
                              size: 14,
                              color: Colors.orange,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${sfx.lightDurationMs}ms',
                              style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      if (sfx.hasLightFx && sfx.lightDelayMs > 0)
                        Row(
                          children: [
                            const Icon(
                              Icons.timelapse,
                              size: 14,
                              color: Colors.orange,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${sfx.lightDelayMs}ms',
                              style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
