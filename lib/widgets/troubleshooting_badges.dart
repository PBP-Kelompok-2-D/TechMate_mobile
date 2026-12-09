import 'package:flutter/material.dart';

/// Chip kecil berikon untuk info perangkat / kategori.
class InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const InfoChip({super.key, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF1F3B56),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: Colors.white70),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

/// Badge rekomendasi: Servis Mandiri / Teknisi / Tukar Tambah.
class RecommendationBadge extends StatelessWidget {
  final String code;
  final String label;
  final bool compact;

  const RecommendationBadge({
    super.key,
    required this.code,
    required this.label,
    this.compact = false,
  });

  static Color colorFor(String code) {
    switch (code) {
      case 'DIY':
        return const Color(0xFF15803D);
      case 'TECHNICIAN':
        return const Color(0xFFB45309);
      case 'REPLACE':
        return const Color(0xFFB91C1C);
      default:
        return const Color(0xFF1F3B56);
    }
  }

  static IconData iconFor(String code) {
    switch (code) {
      case 'DIY':
        return Icons.handyman_rounded;
      case 'TECHNICIAN':
        return Icons.engineering_rounded;
      case 'REPLACE':
        return Icons.swap_horiz_rounded;
      default:
        return Icons.info_outline_rounded;
    }
  }

  static String shortLabel(String code) {
    switch (code) {
      case 'DIY':
        return 'Servis Mandiri';
      case 'TECHNICIAN':
        return 'Ke Teknisi';
      case 'REPLACE':
        return 'Tukar Tambah';
      default:
        return code;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: compact ? 4 : 8,
      ),
      decoration: BoxDecoration(
        color: colorFor(code),
        borderRadius: BorderRadius.circular(compact ? 8 : 12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(iconFor(code), size: compact ? 13 : 18, color: Colors.white),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              compact ? shortLabel(code) : label,
              style: TextStyle(
                color: Colors.white,
                fontSize: compact ? 11 : 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Badge tingkat kesulitan perbaikan.
class DifficultyBadge extends StatelessWidget {
  final String code;
  final String label;

  const DifficultyBadge({super.key, required this.code, required this.label});

  @override
  Widget build(BuildContext context) {
    final color = switch (code) {
      'EASY' => Colors.greenAccent,
      'MEDIUM' => Colors.amberAccent,
      'HARD' => Colors.redAccent,
      _ => Colors.white70,
    };
    final bars = switch (code) {
      'EASY' => 1,
      'MEDIUM' => 2,
      'HARD' => 3,
      _ => 0,
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...List.generate(
          3,
          (i) => Container(
            width: 6,
            height: 14,
            margin: const EdgeInsets.only(right: 2),
            decoration: BoxDecoration(
              color: i < bars ? color : Colors.white12,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
