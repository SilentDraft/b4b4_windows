import 'package:flutter/material.dart';

import '../state/incoming_dispatch_store.dart';
import '../widgets/response_dialog.dart';

class IncomingDispatchPage extends StatelessWidget {
  const IncomingDispatchPage({super.key, required this.onOpenChat});

  final ValueChanged<String> onOpenChat;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<IncomingDispatch>>(
      valueListenable: IncomingDispatchStore.instance.dispatches,
      builder: (context, list, _) {
        final pending = list
            .where((d) => d.decision == DispatchDecision.pending)
            .toList(growable: false);
        final answered = list
            .where((d) => d.decision != DispatchDecision.pending)
            .toList(growable: false);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Header(pending: pending.length, total: list.length),
            const SizedBox(height: 14),
            _SummaryStrip(list: list),
            const SizedBox(height: 14),
            Expanded(
              child: list.isEmpty
                  ? const _EmptyState()
                  : ListView(
                      padding: EdgeInsets.zero,
                      children: [
                        if (pending.isNotEmpty) ...[
                          const _SectionTitle(title: '대응 대기'),
                          for (final d in pending)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _DispatchCard(
                                dispatch: d,
                                onOpenChat: () => onOpenChat(d.id),
                              ),
                            ),
                          const SizedBox(height: 8),
                        ],
                        if (answered.isNotEmpty) ...[
                          const _SectionTitle(title: '응답 완료'),
                          for (final d in answered)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _DispatchCard(
                                dispatch: d,
                                onOpenChat: () => onOpenChat(d.id),
                              ),
                            ),
                        ],
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.pending, required this.total});

  final int pending;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '수신 이송 요청',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF102C69),
                ),
              ),
              SizedBox(height: 4),
              Text(
                '119 구급대원으로부터 들어온 이송 요청을 확인하고 회신합니다.',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF5972A6),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color:
                pending > 0 ? const Color(0xFFFFEBEC) : const Color(0xFFE7F7EE),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                pending > 0
                    ? Icons.priority_high_rounded
                    : Icons.check_circle_outline,
                size: 16,
                color: pending > 0
                    ? const Color(0xFFC4232E)
                    : const Color(0xFF1D8B5E),
              ),
              const SizedBox(width: 6),
              Text(
                pending > 0
                    ? '미응답 $pending건'
                    : '전체 응답 완료',
                style: TextStyle(
                  color: pending > 0
                      ? const Color(0xFFC4232E)
                      : const Color(0xFF1D8B5E),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SummaryStrip extends StatelessWidget {
  const _SummaryStrip({required this.list});

  final List<IncomingDispatch> list;

  @override
  Widget build(BuildContext context) {
    final critical = list
        .where((d) => d.patient.severity == Severity.critical)
        .length;
    final accepted = list
        .where((d) => d.decision == DispatchDecision.accepted)
        .length;
    final declined = list
        .where((d) => d.decision == DispatchDecision.declined)
        .length;

    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            label: '오늘 수신',
            value: '${list.length}건',
            icon: Icons.airport_shuttle_rounded,
            color: const Color(0xFF2A66D9),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SummaryCard(
            label: '중증 환자',
            value: '$critical건',
            icon: Icons.priority_high_rounded,
            color: const Color(0xFFB73939),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SummaryCard(
            label: '수용 확정',
            value: '$accepted건',
            icon: Icons.check_circle_outline,
            color: const Color(0xFF1F9D66),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SummaryCard(
            label: '거절',
            value: '$declined건',
            icon: Icons.cancel_outlined,
            color: const Color(0xFFE07A24),
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD7E2FA)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF657A9F),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    color: Color(0xFF1A315F),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(
        title,
        style: const TextStyle(
          color: Color(0xFF26406D),
          fontWeight: FontWeight.w800,
          fontSize: 13,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFF2F6FF),
              border: Border.all(color: const Color(0xFFDCE6FA)),
            ),
            child: const Icon(Icons.inbox_outlined,
                size: 36, color: Color(0xFF5972A6)),
          ),
          const SizedBox(height: 12),
          const Text(
            '현재 수신된 이송 요청이 없습니다',
            style: TextStyle(
              color: Color(0xFF26406D),
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            '119 연동으로부터 새 요청이 도착하면 자동으로 표시됩니다.',
            style: TextStyle(
              color: Color(0xFF6B82A9),
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _openResponseDialog(
  BuildContext context,
  IncomingDispatch dispatch,
  DispatchDecision decision,
) async {
  final result = await showResponseDialog(
    context: context,
    decision: decision,
    dispatch: dispatch,
  );
  if (result == null) return;
  IncomingDispatchStore.instance.respond(
    dispatch.id,
    decision,
    note: result.note,
    minutesUntilReady: result.minutesUntilReady,
    bayNumber: result.bayNumber,
  );
}

class _DispatchCard extends StatelessWidget {
  const _DispatchCard({
    required this.dispatch,
    required this.onOpenChat,
  });

  final IncomingDispatch dispatch;
  final VoidCallback onOpenChat;

  Color get _accentColor => switch (dispatch.patient.severity) {
        Severity.critical => const Color(0xFFE74848),
        Severity.urgent => const Color(0xFFE09225),
        Severity.stable => const Color(0xFF1F9D66),
      };

  @override
  Widget build(BuildContext context) {
    final p = dispatch.patient;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onOpenChat,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFDCE6FA)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 4,
                height: 110,
                decoration: BoxDecoration(
                  color: _accentColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _SeverityChip(severity: p.severity),
                        const SizedBox(width: 6),
                        _RegionBadge(region: dispatch.regionName),
                        const SizedBox(width: 8),
                        Text(
                          dispatch.callsign,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1A315C),
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '· ${dispatch.crewName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF5E739D),
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        _EtaPill(minutes: dispatch.etaMinutes),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${p.ageGroup} ${p.sex}  ·  ${p.chiefComplaint}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1A315C),
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _VitalPill(label: 'BP', value: p.bp),
                        _VitalPill(label: 'HR', value: p.hr),
                        _VitalPill(label: 'SpO₂', value: p.spo2),
                        _VitalPill(label: 'RR', value: p.rr),
                        _VitalPill(label: 'BT', value: p.bt),
                        _VitalPill(label: '의식', value: p.consciousness),
                        _VitalPill(
                          label: '필요',
                          value: p.specialtyNeeded,
                          highlight: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE7F7EE),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.smart_toy,
                              color: Color(0xFF1D8B5E), size: 14),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              dispatch.aiSummary,
                              style: const TextStyle(
                                color: Color(0xFF136B47),
                                fontWeight: FontWeight.w700,
                                fontSize: 11.5,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text(
                          '수신 ${dispatch.timeLabel}  ·  ${dispatch.distanceKm.toStringAsFixed(1)}km',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF7C91B7),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        if (dispatch.decision == DispatchDecision.pending) ...[
                          _ActionButton(
                            icon: Icons.cancel_outlined,
                            label: '수용 불가',
                            color: const Color(0xFFB73939),
                            onPressed: () =>
                                _openResponseDialog(context, dispatch,
                                    DispatchDecision.declined),
                          ),
                          const SizedBox(width: 6),
                          _ActionButton(
                            icon: Icons.hourglass_top_rounded,
                            label: '수용 대기',
                            color: const Color(0xFFB86A11),
                            onPressed: () =>
                                _openResponseDialog(context, dispatch,
                                    DispatchDecision.standby),
                          ),
                          const SizedBox(width: 6),
                          _ActionButton(
                            icon: Icons.check_circle_rounded,
                            label: '수용 가능',
                            color: const Color(0xFF1F9D66),
                            filled: true,
                            onPressed: () =>
                                _openResponseDialog(context, dispatch,
                                    DispatchDecision.accepted),
                          ),
                        ] else
                          _DecisionTag(decision: dispatch.decision),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EtaPill extends StatelessWidget {
  const _EtaPill({required this.minutes});

  final int minutes;

  @override
  Widget build(BuildContext context) {
    final bool soon = minutes <= 5;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: soon ? const Color(0xFFFFEBEC) : const Color(0xFFFFF1E5),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.schedule,
              size: 13,
              color: soon
                  ? const Color(0xFFC4232E)
                  : const Color(0xFFC55B14)),
          const SizedBox(width: 4),
          Text(
            'ETA $minutes분',
            style: TextStyle(
              color:
                  soon ? const Color(0xFFC4232E) : const Color(0xFFC55B14),
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _VitalPill extends StatelessWidget {
  const _VitalPill({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: highlight
            ? const Color(0xFFFFF1E5)
            : const Color(0xFFF1F5FF),
        borderRadius: BorderRadius.circular(999),
        border: highlight
            ? Border.all(color: const Color(0xFFF1D6A1))
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: highlight
                  ? const Color(0xFFC55B14)
                  : const Color(0xFF8095BC),
            ),
          ),
          const SizedBox(width: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: highlight
                  ? const Color(0xFFC55B14)
                  : const Color(0xFF233E6D),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    if (filled) {
      return FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 16),
        label: Text(label),
        style: FilledButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          textStyle:
              const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
        ),
      );
    }
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color.withValues(alpha: 0.5)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        textStyle:
            const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
      ),
    );
  }
}

class _DecisionTag extends StatelessWidget {
  const _DecisionTag({required this.decision});

  final DispatchDecision decision;

  @override
  Widget build(BuildContext context) {
    final (label, icon, fg, bg) = switch (decision) {
      DispatchDecision.accepted => (
        '수용 확정',
        Icons.check_circle_rounded,
        const Color(0xFF1E8C5D),
        const Color(0xFFE6F6EE),
      ),
      DispatchDecision.standby => (
        '수용 대기',
        Icons.hourglass_top_rounded,
        const Color(0xFFB86A11),
        const Color(0xFFFFF2DF),
      ),
      DispatchDecision.declined => (
        '수용 불가',
        Icons.cancel_rounded,
        const Color(0xFFB73939),
        const Color(0xFFFFE7E7),
      ),
      DispatchDecision.pending => (
        '대기',
        Icons.schedule,
        const Color(0xFF5972A6),
        const Color(0xFFF1F5FF),
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: fg, size: 14),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _RegionBadge extends StatelessWidget {
  const _RegionBadge({required this.region});

  final String region;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFE9F2FF),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.place_rounded,
              size: 11, color: Color(0xFF1D57C7)),
          const SizedBox(width: 3),
          Text(
            region,
            style: const TextStyle(
              color: Color(0xFF1D57C7),
              fontWeight: FontWeight.w800,
              fontSize: 10.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _SeverityChip extends StatelessWidget {
  const _SeverityChip({required this.severity});

  final Severity severity;

  @override
  Widget build(BuildContext context) {
    final (label, fg, bg) = switch (severity) {
      Severity.critical => (
        '중증',
        const Color(0xFFB73939),
        const Color(0xFFFFE7E7),
      ),
      Severity.urgent => (
        '응급',
        const Color(0xFFB86A11),
        const Color(0xFFFFF2DF),
      ),
      Severity.stable => (
        '경증',
        const Color(0xFF1E8C5D),
        const Color(0xFFE6F6EE),
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontWeight: FontWeight.w900,
          fontSize: 12,
        ),
      ),
    );
  }
}
