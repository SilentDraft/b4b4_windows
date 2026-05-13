import 'package:flutter/material.dart';

import '../state/incoming_dispatch_store.dart';
import '../widgets/response_dialog.dart';

class DispatchChatPage extends StatefulWidget {
  const DispatchChatPage({super.key, this.initialDispatchId});

  final String? initialDispatchId;

  @override
  State<DispatchChatPage> createState() => _DispatchChatPageState();
}

class _DispatchChatPageState extends State<DispatchChatPage> {
  String? _focusedId;
  final TextEditingController _input = TextEditingController();
  final ScrollController _chatScroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _focusedId = widget.initialDispatchId;
    IncomingDispatchStore.instance.dispatches.addListener(_onListChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  @override
  void dispose() {
    IncomingDispatchStore.instance.dispatches.removeListener(_onListChanged);
    _input.dispose();
    _chatScroll.dispose();
    super.dispose();
  }

  void _onListChanged() {
    if (!mounted) return;
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  void _scrollToBottom() {
    if (!_chatScroll.hasClients) return;
    _chatScroll.animateTo(
      _chatScroll.position.maxScrollExtent,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  void _send() {
    final id = _focusedId ?? _latestPendingId();
    if (id == null) return;
    IncomingDispatchStore.instance.sendHospitalMessage(id, _input.text);
    _input.clear();
  }

  String? _latestPendingId() {
    final list = IncomingDispatchStore.instance.dispatches.value;
    for (final d in list) {
      if (d.decision == DispatchDecision.pending) return d.id;
    }
    return list.isEmpty ? null : list.first.id;
  }

  @override
  Widget build(BuildContext context) {
    final list = IncomingDispatchStore.instance.dispatches.value;
    final IncomingDispatch? focused = _resolveFocused(list);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Header(region: kCurrentRegion.name, pending: _pendingCount(list)),
        const SizedBox(height: 12),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SidebarList(
                list: list,
                focusedId: focused?.id,
                onSelect: (id) {
                  setState(() {
                    _focusedId = id;
                    IncomingDispatchStore.instance.acknowledge(id);
                  });
                  WidgetsBinding.instance
                      .addPostFrameCallback((_) => _scrollToBottom());
                },
              ),
              const SizedBox(width: 14),
              Expanded(
                child: focused == null
                    ? const _EmptyChat()
                    : _ChatPanel(
                        key: ValueKey(focused.id),
                        focused: focused,
                        scrollController: _chatScroll,
                        inputController: _input,
                        onSend: _send,
                      ),
              ),
              const SizedBox(width: 14),
              SizedBox(
                width: 340,
                child: focused == null
                    ? const _EmptyPatientPanel()
                    : _PatientPanel(dispatch: focused),
              ),
            ],
          ),
        ),
      ],
    );
  }

  IncomingDispatch? _resolveFocused(List<IncomingDispatch> list) {
    if (list.isEmpty) return null;
    final id = _focusedId;
    if (id != null) {
      for (final d in list) {
        if (d.id == id) return d;
      }
    }
    final pending =
        list.where((d) => d.decision == DispatchDecision.pending).toList();
    if (pending.isNotEmpty) return pending.first;
    return list.first;
  }

  int _pendingCount(List<IncomingDispatch> list) =>
      list.where((d) => d.decision == DispatchDecision.pending).length;
}

class _Header extends StatelessWidget {
  const _Header({required this.region, required this.pending});

  final String region;
  final int pending;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    '대화방',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF102C69),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE9F2FF),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$region 통합',
                      style: const TextStyle(
                        color: Color(0xFF1D57C7),
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '$region 소속 ${kCurrentRegion.hospitals.length}개 병원이 함께 참여합니다. 119 구급대원이 환자 정보를 권역에 공유하면 동시에 응답합니다.',
                style: const TextStyle(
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
            color: pending > 0
                ? const Color(0xFFFFEBEC)
                : const Color(0xFFE7F7EE),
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
                pending > 0 ? '미응답 $pending건' : '모두 응답 완료',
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

class _SidebarList extends StatelessWidget {
  const _SidebarList({
    required this.list,
    required this.focusedId,
    required this.onSelect,
  });

  final List<IncomingDispatch> list;
  final String? focusedId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDCE6FA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '오늘 이송 요청',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF26406D),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    for (final h in kCurrentRegion.hospitals)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: h == kSelfHospital
                              ? const Color(0xFFE9F2FF)
                              : const Color(0xFFF1F5FF),
                          borderRadius: BorderRadius.circular(999),
                          border: h == kSelfHospital
                              ? Border.all(
                                  color: const Color(0xFF8DB4F8))
                              : null,
                        ),
                        child: Text(
                          h == kSelfHospital ? '$h ★' : h,
                          style: TextStyle(
                            fontSize: 9.5,
                            color: h == kSelfHospital
                                ? const Color(0xFF1D57C7)
                                : const Color(0xFF6B82A9),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 16, color: Color(0xFFDCE6FA)),
          Expanded(
            child: list.isEmpty
                ? const Center(
                    child: Text(
                      '대기 중',
                      style: TextStyle(
                        color: Color(0xFF6B82A9),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 6),
                    itemBuilder: (context, index) {
                      final d = list[index];
                      final bool focused = d.id == focusedId;
                      final Color accent = switch (d.patient.severity) {
                        Severity.critical => const Color(0xFFE74848),
                        Severity.urgent => const Color(0xFFE09225),
                        Severity.stable => const Color(0xFF1F9D66),
                      };
                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => onSelect(d.id),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 140),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              gradient: focused
                                  ? const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Color(0xFF2A66D9),
                                        Color(0xFF133B89),
                                      ],
                                    )
                                  : null,
                              color: focused ? null : Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: focused
                                    ? const Color(0xFF133B89)
                                    : const Color(0xFFE1EAFB),
                                width: focused ? 2 : 1,
                              ),
                              boxShadow: focused
                                  ? const [
                                      BoxShadow(
                                        color: Color(0x33133B89),
                                        blurRadius: 10,
                                        offset: Offset(0, 4),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: accent,
                                        boxShadow: focused
                                            ? [
                                                BoxShadow(
                                                  color: accent.withValues(
                                                      alpha: 0.7),
                                                  blurRadius: 6,
                                                  spreadRadius: 1,
                                                ),
                                              ]
                                            : null,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      d.timeLabel,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: focused
                                            ? const Color(0xFFB5CDFF)
                                            : const Color(0xFF7C91B7),
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const Spacer(),
                                    _MiniStatus(
                                      decision: d.decision,
                                      onDark: focused,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${d.patient.ageGroup} ${d.patient.sex} · ${d.patient.chiefComplaint}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: focused
                                        ? Colors.white
                                        : const Color(0xFF1A315C),
                                    fontWeight: FontWeight.w800,
                                    height: 1.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _MiniStatus extends StatelessWidget {
  const _MiniStatus({required this.decision, this.onDark = false});

  final DispatchDecision decision;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final (label, fg, bg) = switch (decision) {
      DispatchDecision.accepted => (
        '수용',
        const Color(0xFF1E8C5D),
        const Color(0xFFE6F6EE),
      ),
      DispatchDecision.standby => (
        '대기',
        const Color(0xFFB86A11),
        const Color(0xFFFFF2DF),
      ),
      DispatchDecision.declined => (
        '불가',
        const Color(0xFFB73939),
        const Color(0xFFFFE7E7),
      ),
      DispatchDecision.pending => (
        '미응답',
        const Color(0xFFC4232E),
        const Color(0xFFFFEBEC),
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: onDark
            ? Border.all(color: Colors.white.withValues(alpha: 0.6), width: 1)
            : null,
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: 9.5,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _ChatPanel extends StatelessWidget {
  const _ChatPanel({
    super.key,
    required this.focused,
    required this.scrollController,
    required this.inputController,
    required this.onSend,
  });

  final IncomingDispatch focused;
  final ScrollController scrollController;
  final TextEditingController inputController;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDCE6FA)),
      ),
      child: Column(
        children: [
          _ChatRoomHeader(
            dispatch: focused,
            participantsCount: kCurrentRegion.hospitals.length,
          ),
          Expanded(
            child: ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              children: [
                _DispatchThread(dispatch: focused),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0xFFDCE6FA))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: inputController,
                    decoration: InputDecoration(
                      hintText:
                          '${kCurrentRegion.name} 채팅방에 전달할 메시지를 입력하세요',
                      hintStyle:
                          const TextStyle(color: Color(0xFF7A8FB7)),
                      filled: true,
                      fillColor: const Color(0xFFF7FAFF),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide:
                            const BorderSide(color: Color(0xFFD5E1F8)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide:
                            const BorderSide(color: Color(0xFFD5E1F8)),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                    ),
                    onSubmitted: (_) => onSend(),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton.icon(
                  onPressed: onSend,
                  icon: const Icon(Icons.send_rounded, size: 18),
                  label: const Text('전송'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatRoomHeader extends StatelessWidget {
  const _ChatRoomHeader({
    required this.dispatch,
    required this.participantsCount,
  });

  final IncomingDispatch dispatch;
  final int participantsCount;

  @override
  Widget build(BuildContext context) {
    final Color accent = switch (dispatch.patient.severity) {
      Severity.critical => const Color(0xFFE74848),
      Severity.urgent => const Color(0xFFE09225),
      Severity.stable => const Color(0xFF1F9D66),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Color(0xFFF3F7FF),
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: accent,
            child: const Icon(Icons.airport_shuttle_rounded,
                color: Colors.white, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      dispatch.callsign,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1F3A69),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE9F2FF),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${kCurrentRegion.name} · $participantsCount곳 참여',
                        style: const TextStyle(
                          color: Color(0xFF1D57C7),
                          fontWeight: FontWeight.w800,
                          fontSize: 10.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${dispatch.patient.ageGroup} ${dispatch.patient.sex} · ${dispatch.patient.chiefComplaint} · ETA ${dispatch.etaMinutes}분',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF57709D),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFE7F8EF),
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.smart_toy,
                    color: Color(0xFF1D8B5E), size: 14),
                SizedBox(width: 5),
                Text(
                  'AI 요약 ON',
                  style: TextStyle(
                    color: Color(0xFF1D8B5E),
                    fontWeight: FontWeight.w700,
                    fontSize: 11.5,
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

class _DispatchThread extends StatelessWidget {
  const _DispatchThread({required this.dispatch});

  final IncomingDispatch dispatch;

  @override
  Widget build(BuildContext context) {
    final Color accent = switch (dispatch.patient.severity) {
      Severity.critical => const Color(0xFFE74848),
      Severity.urgent => const Color(0xFFE09225),
      Severity.stable => const Color(0xFF1F9D66),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ThreadHeader(dispatch: dispatch, accent: accent),
        const SizedBox(height: 8),
        _InlinePatientCard(dispatch: dispatch, accent: accent),
        const SizedBox(height: 8),
        for (final msg in dispatch.messages) _Bubble(message: msg),
        if (dispatch.decision == DispatchDecision.pending) ...[
          const SizedBox(height: 4),
          _InlineResponseCard(dispatch: dispatch),
        ],
      ],
    );
  }
}

class _ThreadHeader extends StatelessWidget {
  const _ThreadHeader({
    required this.dispatch,
    required this.accent,
  });

  final IncomingDispatch dispatch;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 1,
              color: const Color(0xFFE3EAF9),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.airport_shuttle_rounded,
                    size: 12, color: accent),
                const SizedBox(width: 6),
                Text(
                  '${dispatch.timeLabel}  ·  ${dispatch.callsign}  ·  ETA ${dispatch.etaMinutes}분',
                  style: TextStyle(
                    color: accent,
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              height: 1,
              color: const Color(0xFFE3EAF9),
            ),
          ),
        ],
      ),
    );
  }
}

class _InlinePatientCard extends StatelessWidget {
  const _InlinePatientCard({
    required this.dispatch,
    required this.accent,
  });

  final IncomingDispatch dispatch;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final p = dispatch.patient;
    return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFF7FAFF),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFDCE6FA)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.account_circle,
                  color: accent, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '${p.ageGroup} ${p.sex}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF1A315C),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(width: 6),
                      _SeverityChip(severity: p.severity),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF1E5),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                              color: const Color(0xFFF1D6A1)),
                        ),
                        child: Text(
                          p.specialtyNeeded,
                          style: const TextStyle(
                            color: Color(0xFFC55B14),
                            fontWeight: FontWeight.w800,
                            fontSize: 10.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    p.chiefComplaint,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF3D517A),
                      fontSize: 12.5,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      _VitalPill(label: 'BP', value: p.bp),
                      _VitalPill(label: 'HR', value: p.hr),
                      _VitalPill(label: 'SpO₂', value: p.spo2),
                      _VitalPill(label: 'RR', value: p.rr),
                      _VitalPill(label: 'BT', value: p.bt),
                      _VitalPill(label: '의식', value: p.consciousness),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ));
  }
}

class _VitalPill extends StatelessWidget {
  const _VitalPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5FF),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              color: Color(0xFF8095BC),
            ),
          ),
          const SizedBox(width: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Color(0xFF233E6D),
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineResponseCard extends StatelessWidget {
  const _InlineResponseCard({required this.dispatch});

  final IncomingDispatch dispatch;

  Future<void> _open(BuildContext context, DispatchDecision decision) async {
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

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7F7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFDADA)),
      ),
      child: Row(
        children: [
          const Icon(Icons.priority_high_rounded,
              size: 18, color: Color(0xFFC4232E)),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              '우리 병원 응답이 필요합니다',
              style: TextStyle(
                color: Color(0xFFC4232E),
                fontWeight: FontWeight.w800,
                fontSize: 12.5,
              ),
            ),
          ),
          OutlinedButton(
            onPressed: () => _open(context, DispatchDecision.declined),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFB73939),
              side: const BorderSide(color: Color(0xFFE7B8B8)),
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              textStyle: const TextStyle(
                  fontWeight: FontWeight.w800, fontSize: 12),
            ),
            child: const Text('수용 불가'),
          ),
          const SizedBox(width: 6),
          OutlinedButton(
            onPressed: () => _open(context, DispatchDecision.standby),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFB86A11),
              side: const BorderSide(color: Color(0xFFEBC893)),
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              textStyle: const TextStyle(
                  fontWeight: FontWeight.w800, fontSize: 12),
            ),
            child: const Text('수용 대기'),
          ),
          const SizedBox(width: 6),
          FilledButton.icon(
            onPressed: () => _open(context, DispatchDecision.accepted),
            icon: const Icon(Icons.check_circle, size: 16),
            label: const Text('수용 가능'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF1F9D66),
              foregroundColor: Colors.white,
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              textStyle: const TextStyle(
                  fontWeight: FontWeight.w800, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});

  final DispatchChatMessage message;

  @override
  Widget build(BuildContext context) {
    if (message.isSystem) {
      return Center(
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5FF),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            message.body,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF60759F),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
    }

    final bool mine = message.fromHospital;
    final Color bubbleBg;
    final Color bubbleBorder;
    Color senderColor = const Color(0xFF3C5784);

    if (message.replyStatus != null) {
      final s = message.replyStatus!;
      switch (s) {
        case DispatchDecision.accepted:
          bubbleBg = const Color(0xFFE6F6EE);
          bubbleBorder = const Color(0xFFBEE8CC);
          senderColor = const Color(0xFF1E8C5D);
        case DispatchDecision.standby:
          bubbleBg = const Color(0xFFFFF2DF);
          bubbleBorder = const Color(0xFFF1D6A1);
          senderColor = const Color(0xFFB86A11);
        case DispatchDecision.declined:
          bubbleBg = const Color(0xFFFCEAEA);
          bubbleBorder = const Color(0xFFF1BFBF);
          senderColor = const Color(0xFFB73939);
        case DispatchDecision.pending:
          bubbleBg = const Color(0xFFF5F8FF);
          bubbleBorder = const Color(0xFFDCE6FA);
      }
    } else if (message.isAi) {
      bubbleBg = const Color(0xFFE7F7EE);
      bubbleBorder = const Color(0xFFBEE8CC);
      senderColor = const Color(0xFF1D8B5E);
    } else if (mine) {
      bubbleBg = const Color(0xFFE9F1FF);
      bubbleBorder = const Color(0xFFDCE6FA);
    } else if (message.fromOtherHospital) {
      bubbleBg = const Color(0xFFF5F8FF);
      bubbleBorder = const Color(0xFFDCE6FA);
    } else {
      bubbleBg = const Color(0xFFF5F8FF);
      bubbleBorder = const Color(0xFFDCE6FA);
    }

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        constraints: const BoxConstraints(maxWidth: 460),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: bubbleBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: bubbleBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (message.isAi) ...[
                  const Icon(Icons.smart_toy,
                      size: 12, color: Color(0xFF1D8B5E)),
                  const SizedBox(width: 4),
                ],
                if (mine) ...[
                  const Icon(Icons.local_hospital_rounded,
                      size: 12, color: Color(0xFF1D57C7)),
                  const SizedBox(width: 4),
                ],
                Text(
                  message.sender,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: senderColor,
                  ),
                ),
                if (mine) ...[
                  const SizedBox(width: 5),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE9F2FF),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      '우리 병원',
                      style: TextStyle(
                        color: Color(0xFF1D57C7),
                        fontWeight: FontWeight.w800,
                        fontSize: 9,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 4),
            Text(
              message.body,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF223A66),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message.time,
              style: const TextStyle(
                fontSize: 10,
                color: Color(0xFF6B82A9),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyChat extends StatelessWidget {
  const _EmptyChat();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDCE6FA)),
      ),
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.forum_outlined,
                size: 36, color: Color(0xFF5972A6)),
            SizedBox(height: 10),
            Text(
              '대기 중',
              style: TextStyle(
                color: Color(0xFF26406D),
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
            SizedBox(height: 4),
            Text(
              '새 이송 요청이 도착하면 이곳에 표시됩니다.',
              style: TextStyle(
                color: Color(0xFF6B82A9),
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyPatientPanel extends StatelessWidget {
  const _EmptyPatientPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDCE6FA)),
      ),
      child: const Center(
        child: Text(
          '환자 정보 없음',
          style: TextStyle(
            color: Color(0xFF6B82A9),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _PatientPanel extends StatelessWidget {
  const _PatientPanel({required this.dispatch});

  final IncomingDispatch dispatch;

  @override
  Widget build(BuildContext context) {
    final p = dispatch.patient;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDCE6FA)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.account_circle,
                    color: Color(0xFF2A66D9), size: 22),
                const SizedBox(width: 6),
                const Text(
                  '환자 정보',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF102C69),
                  ),
                ),
                const Spacer(),
                _SeverityChip(severity: p.severity),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF7FAFF),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${p.ageGroup} ${p.sex}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF1A315C),
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    p.chiefComplaint,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF3D517A),
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const _SectionLabel('바이탈 사인'),
            const SizedBox(height: 6),
            _Row(label: '혈압 (BP)', value: p.bp),
            _Row(label: '맥박 (HR)', value: p.hr),
            _Row(label: '산소포화도 (SpO₂)', value: p.spo2),
            _Row(label: '호흡수 (RR)', value: p.rr),
            _Row(label: '체온 (BT)', value: p.bt),
            _Row(label: '의식', value: p.consciousness),
            const SizedBox(height: 12),
            const _SectionLabel('요구 전문과목'),
            const SizedBox(height: 6),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1E5),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFF1D6A1)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.medical_services_outlined,
                      size: 14, color: Color(0xFFC55B14)),
                  const SizedBox(width: 6),
                  Text(
                    p.specialtyNeeded,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: Color(0xFFC55B14),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const _SectionLabel('AI 트리아지 요약'),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFE7F7EE),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFBEE8CC)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.smart_toy,
                      color: Color(0xFF1D8B5E), size: 16),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      dispatch.aiSummary,
                      style: const TextStyle(
                        color: Color(0xFF136B47),
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const _SectionLabel('이송 정보'),
            const SizedBox(height: 6),
            _Row(label: '출발지', value: dispatch.originAddress),
            _Row(
                label: '거리',
                value: '${dispatch.distanceKm.toStringAsFixed(1)} km'),
            _Row(label: 'ETA', value: '${dispatch.etaMinutes}분'),
            _Row(label: '수신', value: dispatch.timeLabel),
            _Row(label: '권역', value: dispatch.regionName),
            if (dispatch.decision != DispatchDecision.pending) ...[
              const SizedBox(height: 12),
              const _SectionLabel('우리 병원 응답'),
              const SizedBox(height: 6),
              _DecisionTag(decision: dispatch.decision),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        color: Color(0xFF5972A6),
        fontWeight: FontWeight.w800,
        letterSpacing: 0.3,
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                color: Color(0xFF6B82A9),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12.5,
                color: Color(0xFF1A315C),
                fontWeight: FontWeight.w800,
              ),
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
        '대응 대기',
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
