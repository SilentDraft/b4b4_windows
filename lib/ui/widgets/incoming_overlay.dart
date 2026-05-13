import 'package:flutter/material.dart';

import '../state/incoming_dispatch_store.dart';

class IncomingOverlay extends StatefulWidget {
  const IncomingOverlay({super.key, required this.onOpenChat});

  final ValueChanged<String> onOpenChat;

  @override
  State<IncomingOverlay> createState() => _IncomingOverlayState();
}

class _IncomingOverlayState extends State<IncomingOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<IncomingDispatch?>(
      valueListenable: IncomingDispatchStore.instance.alertingDispatch,
      builder: (context, dispatch, _) {
        if (dispatch == null) return const SizedBox.shrink();
        return _AlertCard(
          dispatch: dispatch,
          pulse: _pulse,
          onOpenChat: () {
            IncomingDispatchStore.instance.acknowledge(dispatch.id);
            IncomingDispatchStore.instance.dismissAlert();
            widget.onOpenChat(dispatch.id);
          },
          onAccept: () {
            IncomingDispatchStore.instance
                .respond(dispatch.id, DispatchDecision.accepted);
            IncomingDispatchStore.instance.dismissAlert();
            widget.onOpenChat(dispatch.id);
          },
          onDismiss: () {
            IncomingDispatchStore.instance.dismissAlert();
          },
        );
      },
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({
    required this.dispatch,
    required this.pulse,
    required this.onOpenChat,
    required this.onAccept,
    required this.onDismiss,
  });

  final IncomingDispatch dispatch;
  final Animation<double> pulse;
  final VoidCallback onOpenChat;
  final VoidCallback onAccept;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: onDismiss,
            child: Container(
              color: const Color(0xCC0A1F47),
            ),
          ),
        ),
        Center(
          child: AnimatedBuilder(
            animation: pulse,
            builder: (context, child) {
              final double scale = 1.0 + (pulse.value * 0.02);
              return Transform.scale(scale: scale, child: child);
            },
            child: Container(
              width: 540,
              padding: const EdgeInsets.fromLTRB(28, 22, 28, 22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFFE74848),
                  width: 3,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x55D6121A),
                    blurRadius: 38,
                    offset: Offset(0, 16),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _PulseDot(animation: pulse),
                      const SizedBox(width: 10),
                      const Text(
                        '신규 이송 요청',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFFC4232E),
                          letterSpacing: -0.3,
                        ),
                      ),
                      const Spacer(),
                      _SeverityChip(severity: dispatch.patient.severity),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(Icons.airport_shuttle_rounded,
                          color: Color(0xFF1A315C), size: 22),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              dispatch.callsign,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF1A315C),
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              dispatch.crewName,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF5E739D),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF1E5),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.schedule,
                                color: Color(0xFFC55B14), size: 16),
                            const SizedBox(width: 6),
                            Text(
                              'ETA ${dispatch.etaMinutes}분',
                              style: const TextStyle(
                                color: Color(0xFFC55B14),
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F9FF),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFDCE6FA)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              '${dispatch.patient.ageGroup} ${dispatch.patient.sex}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF1A315C),
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text('·',
                                style: TextStyle(
                                    color: Color(0xFF8095BC),
                                    fontWeight: FontWeight.w800)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                dispatch.patient.chiefComplaint,
                                style: const TextStyle(
                                  color: Color(0xFF1A315C),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'BP ${dispatch.patient.bp}  ·  HR ${dispatch.patient.hr}  ·  SpO₂ ${dispatch.patient.spo2}  ·  의식 ${dispatch.patient.consciousness}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF3D517A),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE7F7EE),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: const Color(0xFFBEE8CC)),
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
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onOpenChat,
                          icon: const Icon(Icons.forum_outlined, size: 18),
                          label: const Text('대화방 열기'),
                          style: OutlinedButton.styleFrom(
                            padding:
                                const EdgeInsets.symmetric(vertical: 14),
                            foregroundColor: const Color(0xFF2A66D9),
                            side: const BorderSide(
                                color: Color(0xFFBCD2FA), width: 1.5),
                            textStyle: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 14),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: FilledButton.icon(
                          onPressed: onAccept,
                          icon: const Icon(Icons.check_circle, size: 20),
                          label: const Text('즉시 수용'),
                          style: FilledButton.styleFrom(
                            padding:
                                const EdgeInsets.symmetric(vertical: 14),
                            backgroundColor: const Color(0xFF1F9D66),
                            foregroundColor: Colors.white,
                            textStyle: const TextStyle(
                                fontWeight: FontWeight.w900, fontSize: 15),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Center(
                    child: TextButton(
                      onPressed: onDismiss,
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF5E739D),
                        textStyle:
                            const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      child: const Text('잠시 후 처리하기'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PulseDot extends StatelessWidget {
  const _PulseDot({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFE74848),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFE74848)
                    .withValues(alpha: 0.5 + animation.value * 0.3),
                blurRadius: 8 + animation.value * 10,
                spreadRadius: 1 + animation.value * 3,
              ),
            ],
          ),
        );
      },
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontWeight: FontWeight.w900,
          fontSize: 13,
        ),
      ),
    );
  }
}
