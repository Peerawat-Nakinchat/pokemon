import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/type_filter_provider.dart';

class PokemonTypeFilter extends ConsumerWidget {
  const PokemonTypeFilter({super.key});

  static const List<String> _types = [
    'All', 'Grass', 'Fire', 'Water', 'Electric', 'Bug', 'Normal',
    'Poison', 'Ground', 'Flying', 'Fighting', 'Psychic', 'Rock',
    'Ghost', 'Ice', 'Dragon', 'Dark', 'Steel', 'Fairy'
  ];

  Color _getTypeColor(String type) {
    if (type == 'All') return Colors.black87;
    
    switch (type.toLowerCase()) {
      case 'fire':     return const Color(0xFFFF6B35);
      case 'water':    return const Color(0xFF4EA8DE);
      case 'grass':    return const Color(0xFF52CC85);
      case 'electric': return const Color(0xFFFFBD00);
      case 'poison':   return const Color(0xFFAB5ACA);
      case 'bug':      return const Color(0xFF8DC63F);
      case 'normal':   return const Color(0xFF9FA19F);
      case 'flying':   return const Color(0xFF748FC9);
      case 'ground':   return const Color(0xFFCC9944);
      case 'psychic':  return const Color(0xFFF85888);
      case 'rock':     return const Color(0xFFB8A038);
      case 'ghost':    return const Color(0xFF705898);
      case 'ice':      return const Color(0xFF98D8D8);
      case 'dragon':   return const Color(0xFF7038F8);
      case 'dark':     return const Color(0xFF705848);
      case 'steel':    return const Color(0xFFB8B8D0);
      case 'fairy':    return const Color(0xFFEE99AC);
      case 'fighting': return const Color(0xFFC03028);
      default:         return const Color(0xFF6C79DB);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedType = ref.watch(typeFilterProvider);
    final width = MediaQuery.of(context).size.width;

    // 📍 ตรวจสอบความกว้างหน้าจอเพื่อสลับโหมด UI อัตโนมัติ
    if (width > 700) {
      return _buildDesktopFilter(ref, selectedType);
    } else {
      return _buildMobileFilter(ref, selectedType);
    }
  }

  // 💻 ─── โหมด Desktop: แถบแคปซูลเลื่อนแนวนอน ───────────────────────
  Widget _buildDesktopFilter(WidgetRef ref, String selectedType) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        physics: const BouncingScrollPhysics(),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: _types.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final type = _types[index];
          final isSelected = selectedType == type;
          final typeColor = _getTypeColor(type);

          return GestureDetector(
            onTap: () => ref.read(typeFilterProvider.notifier).setType(type),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: isSelected ? typeColor : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? typeColor : Colors.grey.shade300,
                  width: 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: typeColor.withValues(alpha: 0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        )
                      ]
                    : [],
              ),
              alignment: Alignment.center,
              child: Text(
                type,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black54,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  fontSize: 14,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // 📱 ─── โหมด Mobile: Dropdown สไตล์มินิมอล ─────────────────────────
  Widget _buildMobileFilter(WidgetRef ref, String selectedType) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: selectedType,
            isExpanded: true,
            icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.black45, size: 26),
            dropdownColor: Colors.white,
            borderRadius: BorderRadius.circular(16),
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
            onChanged: (String? newValue) {
              if (newValue != null) {
                ref.read(typeFilterProvider.notifier).setType(newValue);
              }
            },
            items: _types.map<DropdownMenuItem<String>>((String type) {
              final isCurrent = type == selectedType;
              final typeColor = _getTypeColor(type);

              return DropdownMenuItem<String>(
                value: type,
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: typeColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      type,
                      style: TextStyle(
                        fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w500,
                        color: isCurrent ? typeColor : Colors.black87,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}