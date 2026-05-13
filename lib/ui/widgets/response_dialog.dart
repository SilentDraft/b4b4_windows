import 'package:flutter/material.dart';

import '../state/incoming_dispatch_store.dart';

class ResponseInput {
  const ResponseInput({
    required this.note,
    this.minutesUntilReady,
    this.bayNumber,
  });

  final String note;
  final int? minutesUntilReady;
  final int? bayNumber;
}

Future<ResponseInput?> showResponseDialog({
  required BuildContext context,
  required DispatchDecision decision,
  required IncomingDispatch dispatch,
}) {
  return showDialog<ResponseInput>(
    context: context,
    barrierColor: const Color(0xCC0A1F47),
    builder: (context) => _ResponseDialog(
      decision: decision,
      dispatch: dispatch,
    ),
  );
}

class _ResponseDialog extends StatefulWidget {
  const _ResponseDialog({
    required this.decision,
    required this.dispatch,
  });

  final DispatchDecision decision;
  final IncomingDispatch dispatch;

  @override
  State<_ResponseDialog> createState() => _ResponseDialogState();
}

class _ResponseDialogState extends State<_ResponseDialog> {
  late int _minutesUntilReady;
  late int _bayNumber;
  late TextEditingController _noteController;
  String? _selectedPresetReason;

  @override
  void initState() {
    super.initState();
    _minutesUntilReady = switch (widget.decision) {
      DispatchDecision.standby => 10,
      DispatchDecision.accepted => 0,
      _ => 0,
    };
    _bayNumber = 1;
    _noteController = TextEditingController();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (title, subtitle, accent, accentBg, icon) =
        _decorations(widget.decision);

    return Dialog(
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color(0x440B1C40),
                blurRadius: 38,
                offset: Offset(0, 18),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
                decoration: BoxDecoration(
                  color: accentBg,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: accent, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              color: accent,
                              fontWeight: FontWeight.w900,
                              fontSize: 18,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: TextStyle(
                              color: accent.withValues(alpha: 0.85),
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
                child: _PatientSummary(dispatch: widget.dispatch),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _buildBody(accent),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF5972A6),
                          side: const BorderSide(color: Color(0xFFD2DCF2)),
                          padding:
                              const EdgeInsets.symmetric(vertical: 13),
                          textStyle: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 13),
                        ),
                        child: const Text('취소'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: FilledButton.icon(
                        onPressed: _onSubmit,
                        icon: Icon(icon, size: 18),
                        label: Text(_submitLabel()),
                        style: FilledButton.styleFrom(
                          backgroundColor: accent,
                          foregroundColor: Colors.white,
                          padding:
                              const EdgeInsets.symmetric(vertical: 13),
                          textStyle: const TextStyle(
                              fontWeight: FontWeight.w900, fontSize: 13),
                        ),
                      ),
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

  Widget _buildBody(Color accent) {
    switch (widget.decision) {
      case DispatchDecision.accepted:
        return _AcceptedBody(
          bayNumber: _bayNumber,
          onBayChanged: (v) => setState(() => _bayNumber = v),
          noteController: _noteController,
          accent: accent,
        );
      case DispatchDecision.standby:
        return _StandbyBody(
          minutesUntilReady: _minutesUntilReady,
          onMinutesChanged: (v) =>
              setState(() => _minutesUntilReady = v),
          noteController: _noteController,
          accent: accent,
          selectedReason: _selectedPresetReason,
          onReasonSelected: (r) => setState(() {
            _selectedPresetReason = r;
            _noteController.text = r;
          }),
        );
      case DispatchDecision.declined:
        return _DeclinedBody(
          noteController: _noteController,
          accent: accent,
          selectedReason: _selectedPresetReason,
          onReasonSelected: (r) => setState(() {
            _selectedPresetReason = r;
            _noteController.text = r;
          }),
        );
      case DispatchDecision.pending:
        return const SizedBox.shrink();
    }
  }

  String _submitLabel() {
    return switch (widget.decision) {
      DispatchDecision.accepted => '수용 확정 전송',
      DispatchDecision.standby => '대기 응답 전송',
      DispatchDecision.declined => '불가 응답 전송',
      DispatchDecision.pending => '전송',
    };
  }

  void _onSubmit() {
    final note = _noteController.text.trim();
    Navigator.of(context).pop(ResponseInput(
      note: note,
      minutesUntilReady: widget.decision == DispatchDecision.standby
          ? _minutesUntilReady
          : null,
      bayNumber: widget.decision == DispatchDecision.accepted
          ? _bayNumber
          : null,
    ));
  }

  (String, String, Color, Color, IconData) _decorations(
      DispatchDecision d) {
    return switch (d) {
      DispatchDecision.accepted => (
        '수용 가능 응답',
        '환자 도착 즉시 처치 가능한 상태로 답변합니다.',
        const Color(0xFF1F9D66),
        const Color(0xFFE6F6EE),
        Icons.check_circle_rounded,
      ),
      DispatchDecision.standby => (
        '수용 대기 응답',
        '얼마나 기다려야 수용 가능한지 알려주세요.',
        const Color(0xFFB86A11),
        const Color(0xFFFFF2DF),
        Icons.hourglass_top_rounded,
      ),
      DispatchDecision.declined => (
        '수용 불가 응답',
        '수용 불가 사유를 명확히 전달해주세요.',
        const Color(0xFFB73939),
        const Color(0xFFFFE7E7),
        Icons.cancel_rounded,
      ),
      DispatchDecision.pending => (
        '응답',
        '응답 내용을 입력해주세요.',
        const Color(0xFF2A66D9),
        const Color(0xFFE9F2FF),
        Icons.send_rounded,
      ),
    };
  }
}

class _PatientSummary extends StatelessWidget {
  const _PatientSummary({required this.dispatch});

  final IncomingDispatch dispatch;

  @override
  Widget build(BuildContext context) {
    final p = dispatch.patient;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAFF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFDCE6FA)),
      ),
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
              const SizedBox(width: 8),
              _MiniSeverity(severity: p.severity),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1E5),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0xFFF1D6A1)),
                ),
                child: Text(
                  'ETA ${dispatch.etaMinutes}분',
                  style: const TextStyle(
                    color: Color(0xFFC55B14),
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${p.chiefComplaint}  ·  ${dispatch.callsign}',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: Color(0xFF3D517A),
              fontSize: 12,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'BP ${p.bp}  ·  HR ${p.hr}  ·  SpO₂ ${p.spo2}  ·  의식 ${p.consciousness}',
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF5972A6),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniSeverity extends StatelessWidget {
  const _MiniSeverity({required this.severity});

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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontWeight: FontWeight.w900,
          fontSize: 11,
        ),
      ),
    );
  }
}

class _AcceptedBody extends StatelessWidget {
  const _AcceptedBody({
    required this.bayNumber,
    required this.onBayChanged,
    required this.noteController,
    required this.accent,
  });

  final int bayNumber;
  final ValueChanged<int> onBayChanged;
  final TextEditingController noteController;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _FieldLabel('확보 베드 수'),
        const SizedBox(height: 6),
        _Stepper(
          value: bayNumber,
          min: 1,
          max: 8,
          onChanged: onBayChanged,
          accent: accent,
          suffix: '병상',
        ),
        const SizedBox(height: 14),
        const _FieldLabel('전달 메모 (선택)'),
        const SizedBox(height: 6),
        _NoteField(
          controller: noteController,
          hint: '예: 외상외과 협진 준비 완료. 도착 즉시 처치 시작 가능합니다.',
        ),
      ],
    );
  }
}

class _StandbyBody extends StatelessWidget {
  const _StandbyBody({
    required this.minutesUntilReady,
    required this.onMinutesChanged,
    required this.noteController,
    required this.accent,
    required this.selectedReason,
    required this.onReasonSelected,
  });

  final int minutesUntilReady;
  final ValueChanged<int> onMinutesChanged;
  final TextEditingController noteController;
  final Color accent;
  final String? selectedReason;
  final ValueChanged<String> onReasonSelected;

  static const List<String> _presets = [
    '처치실 정리 중',
    '외상외과 협진 대기',
    '응급 수술 진행 중',
    '베드 회전 대기',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _FieldLabel('예상 수용 가능 시간'),
        const SizedBox(height: 6),
        _Stepper(
          value: minutesUntilReady,
          min: 1,
          max: 60,
          step: 5,
          onChanged: onMinutesChanged,
          accent: accent,
          suffix: '분 후',
        ),
        const SizedBox(height: 14),
        const _FieldLabel('대기 사유'),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final r in _presets)
              _ReasonChip(
                label: r,
                selected: selectedReason == r,
                onTap: () => onReasonSelected(r),
                accent: accent,
              ),
          ],
        ),
        const SizedBox(height: 10),
        _NoteField(
          controller: noteController,
          hint: '추가 사유 또는 안내사항 (선택)',
        ),
      ],
    );
  }
}

class _DeclinedBody extends StatelessWidget {
  const _DeclinedBody({
    required this.noteController,
    required this.accent,
    required this.selectedReason,
    required this.onReasonSelected,
  });

  final TextEditingController noteController;
  final Color accent;
  final String? selectedReason;
  final ValueChanged<String> onReasonSelected;

  static const List<String> _presets = [
    '응급실 만실',
    '해당 전문과목 부재',
    '필수 장비(CT/MRI) 점검 중',
    '중증 동시 발생으로 추가 수용 불가',
    '소아 / 산모 등 전담과 부재',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _FieldLabel('불가 사유 (필수)'),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final r in _presets)
              _ReasonChip(
                label: r,
                selected: selectedReason == r,
                onTap: () => onReasonSelected(r),
                accent: accent,
              ),
          ],
        ),
        const SizedBox(height: 10),
        _NoteField(
          controller: noteController,
          hint: '구급대원에게 전달할 상세 사유를 적어주세요',
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF7F7),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFFFDADA)),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline,
                  size: 14, color: Color(0xFFC4232E)),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  '수용 불가는 권역 채팅방의 다른 병원에게도 전달됩니다.',
                  style: TextStyle(
                    color: Color(0xFFC4232E),
                    fontWeight: FontWeight.w700,
                    fontSize: 11.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        color: Color(0xFF26406D),
        fontWeight: FontWeight.w800,
        letterSpacing: 0.2,
      ),
    );
  }
}

class _NoteField extends StatelessWidget {
  const _NoteField({required this.controller, required this.hint});

  final TextEditingController controller;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      minLines: 2,
      maxLines: 3,
      style: const TextStyle(
        fontSize: 13,
        color: Color(0xFF1A315C),
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF7A8FB7), fontSize: 12.5),
        filled: true,
        fillColor: const Color(0xFFF7FAFF),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFD5E1F8)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFD5E1F8)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF8DB4F8)),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    );
  }
}

class _ReasonChip extends StatelessWidget {
  const _ReasonChip({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.accent,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: selected
                ? accent.withValues(alpha: 0.12)
                : Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected
                  ? accent.withValues(alpha: 0.5)
                  : const Color(0xFFE1EAFB),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? accent : const Color(0xFF26406D),
              fontWeight: FontWeight.w800,
              fontSize: 11.5,
            ),
          ),
        ),
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.accent,
    required this.suffix,
    this.step = 1,
  });

  final int value;
  final int min;
  final int max;
  final int step;
  final ValueChanged<int> onChanged;
  final Color accent;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAFF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD5E1F8)),
      ),
      child: Row(
        children: [
          _RoundIconButton(
            icon: Icons.remove,
            onPressed: value > min
                ? () => onChanged((value - step).clamp(min, max))
                : null,
          ),
          Expanded(
            child: Center(
              child: RichText(
                text: TextSpan(
                  text: '$value',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: accent,
                    fontSize: 22,
                  ),
                  children: [
                    TextSpan(
                      text: '  $suffix',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF5972A6),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          _RoundIconButton(
            icon: Icons.add,
            onPressed: value < max
                ? () => onChanged((value + step).clamp(min, max))
                : null,
          ),
        ],
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onPressed,
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: enabled
                ? const Color(0xFFE8F1FF)
                : const Color(0xFFF1F5FF),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 18,
            color: enabled
                ? const Color(0xFF2A66D9)
                : const Color(0xFFB7C5E0),
          ),
        ),
      ),
    );
  }
}
