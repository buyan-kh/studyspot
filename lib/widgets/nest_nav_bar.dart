import 'package:material_ui/material_ui.dart';

import '../theme.dart';

class NestNavBar extends StatelessWidget {
  const NestNavBar({super.key, required this.index, required this.onTap});

  final int index;
  final ValueChanged<int> onTap;

  static const _items = [
    ('nav-home', 'Home', Icons.home_outlined, Icons.home_rounded),
    ('nav-map', 'Map', Icons.map_outlined, Icons.map_rounded),
    ('nav-add', 'Add Spot', Icons.add_rounded, Icons.add_rounded),
    (
      'nav-favorites',
      'Favorites',
      Icons.favorite_border_rounded,
      Icons.favorite_rounded,
    ),
    (
      'nav-profile',
      'Profile',
      Icons.person_outline_rounded,
      Icons.person_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 12,
      shadowColor: const Color(0x221B2A4A),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: _NavItem(
                    itemKey: ValueKey(_items[i].$1),
                    icon: index == i ? _items[i].$4 : _items[i].$3,
                    label: _items[i].$2,
                    selected: index == i,
                    isAdd: i == 2,
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.itemKey,
    required this.icon,
    required this.label,
    required this.selected,
    required this.isAdd,
    required this.onTap,
  });

  final Key itemKey;
  final IconData icon;
  final String label;
  final bool selected;
  final bool isAdd;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.coralDeep : AppColors.muted;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        key: itemKey,
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: isAdd ? 42 : 52,
                height: 34,
                decoration: BoxDecoration(
                  color:
                      isAdd
                          ? AppColors.coralDeep
                          : selected
                          ? AppColors.blush
                          : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  color: isAdd ? Colors.white : color,
                  size: 23,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: nunito(size: 11, weight: FontWeight.w800, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
