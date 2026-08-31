import 'package:flutter/material.dart';

class AvatarPreset {
  final String label;
  final String url;
  
  const AvatarPreset(this.label, this.url);
}

const List<AvatarPreset> cyberPresets = [
  AvatarPreset('Hacker', 'https://api.dicebear.com/7.x/bottts/png?seed=Hacker'),
  AvatarPreset('Architect', 'https://api.dicebear.com/7.x/bottts/png?seed=Architect'),
  AvatarPreset('Ninja', 'https://api.dicebear.com/7.x/bottts/png?seed=Ninja'),
  AvatarPreset('AI Engineer', 'https://api.dicebear.com/7.x/bottts/png?seed=AIEngineer'),
  AvatarPreset('Cyberpunk Bot', 'https://api.dicebear.com/7.x/bottts/png?seed=CyberpunkBot'),
  AvatarPreset('Cloud Wizard', 'https://api.dicebear.com/7.x/bottts/png?seed=CloudWizard'),
];

class AvatarPickerBottomSheet extends StatelessWidget {
  final String currentAvatarUrl;
  final ValueChanged<String> onAvatarSelected;

  const AvatarPickerBottomSheet({
    super.key,
    required this.currentAvatarUrl,
    required this.onAvatarSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Select Avatar',
                style: Theme.of(context).textTheme.displayMedium,
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 24),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.8,
            ),
            itemCount: cyberPresets.length,
            itemBuilder: (context, index) {
              final preset = cyberPresets[index];
              final isSelected = preset.url == currentAvatarUrl;
              
              return GestureDetector(
                onTap: () {
                  onAvatarSelected(preset.url);
                  Navigator.pop(context);
                },
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? Theme.of(context).primaryColor
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 32,
                        backgroundColor: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                        backgroundImage: NetworkImage(preset.url),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      preset.label,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isSelected
                            ? Theme.of(context).primaryColor
                            : Theme.of(context).textTheme.bodySmall?.color,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () {
              // Show text dialog for custom URL
              Navigator.pop(context);
              _showCustomUrlDialog(context);
            },
            icon: const Icon(Icons.link),
            label: const Text('Use Custom URL'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              foregroundColor: Theme.of(context).primaryColor,
              side: BorderSide(color: Theme.of(context).primaryColor),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCustomUrlDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: Text('Custom Avatar URL', style: Theme.of(context).textTheme.displayMedium),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: 'https://...',
            filled: true,
            fillColor: Theme.of(context).scaffoldBackgroundColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                onAvatarSelected(controller.text);
              }
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
