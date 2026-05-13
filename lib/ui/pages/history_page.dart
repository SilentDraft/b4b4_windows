import 'package:flutter/material.dart';

import '../state/incoming_dispatch_store.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<IncomingDispatch>>(
      valueListenable: IncomingDispatchStore.instance.dispatches,
      builder: (context, list, _) {
        final answered = list
            .where((d) => d.decision != DispatchDecision.pending)
            .toList(growable: false);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '이송 기록',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: Color(0xFF102C69),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              '응답을 마친 이송 요청 내역을 시간 순서대로 확인합니다.',
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF5972A6),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: Colors.white,
                border: Border.all(color: const Color(0xFFDCE6FA)),
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    _HeaderCell(flex: 16, text: '시각'),
                    _HeaderCell(flex: 22, text: '구급대'),
                    _HeaderCell(flex: 28, text: '환자 / 주증상'),
                    _HeaderCell(flex: 14, text: 'ETA'),
                    _HeaderCell(flex: 20, text: '응답'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: answered.isEmpty
                  ? const Center(
                      child: Text(
                        '아직 완료된 이송 기록이 없습니다.',
                        style: TextStyle(
                          color: Color(0xFF6B82A9),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: answered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 6),
                      itemBuilder: (context, index) {
                        final d = answered[index];
                        return _HistoryRow(dispatch: d, striped: index.isEven);
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell({required this.flex, required this.text});

  final int flex;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w800,
          color: Color(0xFF26406D),
          fontSize: 12.5,
        ),
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.dispatch, required this.striped});

  final IncomingDispatch dispatch;
  final bool striped;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: striped ? const Color(0xFFFCFDFF) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE3EAF9)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 16,
            child: Text(
              dispatch.timeLabel,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: Color(0xFF1A315C),
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            flex: 22,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dispatch.callsign,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A315C),
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  dispatch.crewName,
                  style: const TextStyle(
                    color: Color(0xFF5E739D),
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 28,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${dispatch.patient.ageGroup} ${dispatch.patient.sex}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A315C),
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  dispatch.patient.chiefComplaint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF3D517A),
                    fontWeight: FontWeight.w700,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 14,
            child: Text(
              '${dispatch.etaMinutes}분',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: Color(0xFFC55B14),
                fontSize: 12.5,
              ),
            ),
          ),
          Expanded(
            flex: 20,
            child: _DecisionTag(decision: dispatch.decision),
          ),
        ],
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
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
      ),
    );
  }
}
