import 'package:flutter/material.dart';

import '../navigation/app_section.dart';
import '../state/incoming_dispatch_store.dart';

class HospitalNavigationBar extends StatelessWidget {
  const HospitalNavigationBar({
    super.key,
    required this.selectedSection,
    required this.onSectionChanged,
  });

  final AppSection selectedSection;
  final ValueChanged<AppSection> onSectionChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 18),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF133B89), Color(0xFF0A2459)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '삐4삐4',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w900,
            ),
          ),
          const Text(
            'Emergency',
            style: TextStyle(
              color: Color(0xFF90B8FF),
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              'Hospital',
              style: TextStyle(
                color: Color(0xFFC3D7FF),
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 26),
          for (final section in AppSection.values)
            _NavItem(
              icon: section.icon,
              title: section.title,
              selected: selectedSection == section,
              onTap: () => onSectionChanged(section),
              badgeBuilder: section == AppSection.incoming
                  ? _buildIncomingBadge
                  : null,
            ),
          const Spacer(),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
            child: const Row(
              children: [
                Icon(Icons.local_hospital_rounded,
                    color: Color(0xFFB5CDFF), size: 16),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '배재대학교병원\n응급의학과',
                    style: TextStyle(
                      color: Color(0xFFEAF1FF),
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Row(
            children: [
              Icon(Icons.sos, color: Color(0xFFFF6F6F), size: 18),
              SizedBox(width: 8),
              Text(
                '119 실시간 연동',
                style: TextStyle(
                  color: Color(0xFFC7DAFF),
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIncomingBadge(BuildContext context) {
    return ValueListenableBuilder<List<IncomingDispatch>>(
      valueListenable: IncomingDispatchStore.instance.dispatches,
      builder: (context, list, _) {
        final int pending =
            list.where((d) => d.decision == DispatchDecision.pending).length;
        if (pending == 0) return const SizedBox.shrink();
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: const Color(0xFFE74848),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            '$pending',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        );
      },
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.title,
    required this.selected,
    required this.onTap,
    this.badgeBuilder,
  });

  final IconData icon;
  final String title;
  final bool selected;
  final VoidCallback onTap;
  final WidgetBuilder? badgeBuilder;

  @override
  Widget build(BuildContext context) {
    final Color fg = selected ? Colors.white : const Color(0xFFC3D7FF);
    final Color bg = selected ? const Color(0x332B6BE0) : Colors.transparent;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(icon, color: fg, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: fg,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ),
                if (badgeBuilder != null) badgeBuilder!(context),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
