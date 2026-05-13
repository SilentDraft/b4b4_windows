import 'package:flutter/material.dart';

import '../state/incoming_dispatch_store.dart';

class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<IncomingDispatch>>(
      valueListenable: IncomingDispatchStore.instance.dispatches,
      builder: (context, list, _) {
        final events = _buildEvents(list);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '알림',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: Color(0xFF102C69),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              '이송 요청 도착, 응답 결과, 시스템 변동 사항을 시간순으로 모아 보여줍니다.',
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF5972A6),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: events.isEmpty
                  ? const Center(
                      child: Text(
                        '표시할 알림이 없습니다.',
                        style: TextStyle(
                          color: Color(0xFF6B82A9),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: events.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) =>
                          _AlertItem(event: events[index]),
                    ),
            ),
          ],
        );
      },
    );
  }

  List<_AlertEvent> _buildEvents(List<IncomingDispatch> list) {
    final events = <_AlertEvent>[];
    for (final d in list) {
      events.add(_AlertEvent(
        time: d.timeLabel,
        title: '${d.patient.severity.severityLabel} 이송 요청',
        body:
            '${d.callsign} · ${d.patient.ageGroup} ${d.patient.sex} · ${d.patient.chiefComplaint}',
        kind: _AlertKind.incoming,
        severity: d.patient.severity,
      ));
      if (d.decision != DispatchDecision.pending) {
        final (text, kind) = switch (d.decision) {
          DispatchDecision.accepted => ('수용 확정', _AlertKind.accepted),
          DispatchDecision.standby => ('수용 대기 응답', _AlertKind.standby),
          DispatchDecision.declined => ('수용 불가 응답', _AlertKind.declined),
          DispatchDecision.pending => ('대기', _AlertKind.incoming),
        };
        events.add(_AlertEvent(
          time: d.timeLabel,
          title: text,
          body: '${d.callsign} 이송 요청에 대한 응답이 전송되었습니다.',
          kind: kind,
          severity: d.patient.severity,
        ));
      }
    }
    return events;
  }
}

extension on Severity {
  String get severityLabel => switch (this) {
        Severity.critical => '중증',
        Severity.urgent => '응급',
        Severity.stable => '경증',
      };
}

enum _AlertKind { incoming, accepted, standby, declined }

class _AlertEvent {
  const _AlertEvent({
    required this.time,
    required this.title,
    required this.body,
    required this.kind,
    required this.severity,
  });

  final String time;
  final String title;
  final String body;
  final _AlertKind kind;
  final Severity severity;
}

class _AlertItem extends StatelessWidget {
  const _AlertItem({required this.event});

  final _AlertEvent event;

  @override
  Widget build(BuildContext context) {
    final (icon, fg, bg) = switch (event.kind) {
      _AlertKind.incoming => (
        Icons.airport_shuttle_rounded,
        const Color(0xFF2A66D9),
        const Color(0xFFE9F2FF),
      ),
      _AlertKind.accepted => (
        Icons.check_circle_rounded,
        const Color(0xFF1F9D66),
        const Color(0xFFE6F6EE),
      ),
      _AlertKind.standby => (
        Icons.hourglass_top_rounded,
        const Color(0xFFB86A11),
        const Color(0xFFFFF2DF),
      ),
      _AlertKind.declined => (
        Icons.cancel_rounded,
        const Color(0xFFB73939),
        const Color(0xFFFFE7E7),
      ),
    };

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDCE6FA)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: fg, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      event.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1A315C),
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        event.time,
                        style: TextStyle(
                          color: fg,
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  event.body,
                  style: const TextStyle(
                    color: Color(0xFF3D517A),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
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
