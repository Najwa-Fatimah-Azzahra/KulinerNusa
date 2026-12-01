import 'package:flutter/material.dart';

BoxDecoration adminElevatedCardDecoration({
  Color? color,
  List<Color>? gradientColors,
  Color? borderColor,
}) {
  return BoxDecoration(
    color: gradientColors == null ? (color ?? Colors.white) : null,
    gradient: gradientColors != null
        ? LinearGradient(
            colors: gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        : null,
    borderRadius: BorderRadius.circular(18),
    border: Border.all(color: borderColor ?? const Color(0xFFEDE6DC)),
    boxShadow: [
      BoxShadow(
        color: const Color(0xFF3E2723).withValues(alpha: 0.06),
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
    ],
  );
}

class AdminStatCard extends StatelessWidget {
  final String label;
  final String value;
  final String sublabel;
  final IconData icon;
  final Color accent;
  final List<Color> gradientColors;
  final VoidCallback? onTap;

  const AdminStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.sublabel,
    required this.icon,
    required this.accent,
    required this.gradientColors,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: adminElevatedCardDecoration(
            gradientColors: gradientColors,
            borderColor: accent.withValues(alpha: 0.15),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(label, style: const TextStyle(fontSize: 13, color: Color(0xFF4A423E), fontWeight: FontWeight.w600)),
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                    child: Icon(icon, color: Colors.white, size: 16),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: accent, height: 1.1)),
              const SizedBox(height: 4),
              Text(sublabel, style: const TextStyle(fontSize: 11, color: Color(0xFF7A726D))),
            ],
          ),
        ),
      ),
    );
  }
}

class AdminAttentionRow extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final int count;
  final Color badgeColor;
  final VoidCallback onTap;

  const AdminAttentionRow({
    super.key,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.count,
    required this.badgeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF2D2522))),
                  Text(subtitle, style: const TextStyle(fontSize: 12, color: Color(0xFF7A726D))),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: badgeColor, borderRadius: BorderRadius.circular(20)),
              child: Text('$count', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}

class AdminPopularRow extends StatelessWidget {
  final int rank;
  final String name;
  final String city;
  final int count;
  final double progress;
  final Color color;

  const AdminPopularRow({
    super.key,
    required this.rank,
    required this.name,
    required this.city,
    required this.count,
    required this.progress,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(6)),
              child: Center(
                child: Text('$rank', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: color)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF2D2522))),
                  Text(city, style: const TextStyle(fontSize: 11, color: Color(0xFF7A726D))),
                ],
              ),
            ),
            Text('$count ulasan', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: Color(0xFF4A423E))),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 5,
            color: color,
            backgroundColor: color.withValues(alpha: 0.12),
          ),
        ),
      ],
    );
  }
}
