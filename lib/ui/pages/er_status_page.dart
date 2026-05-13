import 'package:flutter/material.dart';

class ErStatusPage extends StatefulWidget {
  const ErStatusPage({super.key});

  @override
  State<ErStatusPage> createState() => _ErStatusPageState();
}

enum _Admit { available, waiting, unavailable }

class _Department {
  _Department({
    required this.name,
    required this.status,
    required this.onDutyDoctor,
  });

  String name;
  _Admit status;
  String onDutyDoctor;
}

class _ErStatusPageState extends State<ErStatusPage> {
  _Admit _admitStatus = _Admit.available;
  int _availableBeds = 3;
  int _totalBeds = 12;
  int _waitingPatients = 5;
  int _severePatients = 2;
  bool _negativePressureRoom = true;
  bool _resuscitationBay = true;
  bool _ctAvailable = true;
  bool _mriAvailable = false;
  final TextEditingController _noteController = TextEditingController(
      text: '신경외과 정상 운영 중. 흉부외과 야간 대응 가능.');

  final List<_Department> _departments = [
    _Department(
      name: '신경외과',
      status: _Admit.available,
      onDutyDoctor: '김태호 전문의',
    ),
    _Department(
      name: '외상외과',
      status: _Admit.available,
      onDutyDoctor: '조연우 전문의',
    ),
    _Department(
      name: '심혈관내과',
      status: _Admit.waiting,
      onDutyDoctor: '고희경 전문의',
    ),
    _Department(
      name: '소화기내과',
      status: _Admit.available,
      onDutyDoctor: '김민식 전문의',
    ),
    _Department(
      name: '응급의학과',
      status: _Admit.available,
      onDutyDoctor: '당직 3인',
    ),
    _Department(
      name: '소아응급',
      status: _Admit.unavailable,
      onDutyDoctor: '익일 08시 복귀',
    ),
  ];

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Header(admitStatus: _admitStatus),
        const SizedBox(height: 14),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Section(
                  title: '수용 가능 상태',
                  description:
                      '여기서 설정한 값이 119 구급대원의 대시보드와 채팅방에 실시간 반영됩니다.',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          for (final s in _Admit.values)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: _AdmitChip(
                                status: s,
                                selected: _admitStatus == s,
                                onTap: () => setState(() {
                                  _admitStatus = s;
                                }),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _StepperField(
                              label: '가용 병상',
                              value: _availableBeds,
                              onChanged: (v) =>
                                  setState(() => _availableBeds = v),
                              max: _totalBeds,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StepperField(
                              label: '전체 병상',
                              value: _totalBeds,
                              onChanged: (v) => setState(() {
                                _totalBeds = v;
                                if (_availableBeds > _totalBeds) {
                                  _availableBeds = _totalBeds;
                                }
                              }),
                              max: 30,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StepperField(
                              label: '대기 환자',
                              value: _waitingPatients,
                              onChanged: (v) =>
                                  setState(() => _waitingPatients = v),
                              max: 30,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StepperField(
                              label: '중증 환자',
                              value: _severePatients,
                              onChanged: (v) =>
                                  setState(() => _severePatients = v),
                              max: 20,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _Section(
                  title: '시설 가용',
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _FacilityToggle(
                        label: '음압격리실',
                        value: _negativePressureRoom,
                        onChanged: (v) =>
                            setState(() => _negativePressureRoom = v),
                      ),
                      _FacilityToggle(
                        label: '소생실',
                        value: _resuscitationBay,
                        onChanged: (v) =>
                            setState(() => _resuscitationBay = v),
                      ),
                      _FacilityToggle(
                        label: 'CT',
                        value: _ctAvailable,
                        onChanged: (v) =>
                            setState(() => _ctAvailable = v),
                      ),
                      _FacilityToggle(
                        label: 'MRI',
                        value: _mriAvailable,
                        onChanged: (v) =>
                            setState(() => _mriAvailable = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _Section(
                  title: '전문과목 가용 여부',
                  child: Column(
                    children: [
                      for (final dept in _departments)
                        _DepartmentRow(
                          department: dept,
                          onChanged: (s) =>
                              setState(() => dept.status = s),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _Section(
                  title: '메모',
                  description:
                      '특이 상황 (장비 점검, 인력 교대 등)을 메모로 남기면 대시보드에 함께 표시됩니다.',
                  child: TextField(
                    controller: _noteController,
                    minLines: 2,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: '예: 응급실 정원 초과 임박. 외상외과 환자 우선 협의 부탁드립니다.',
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
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide:
                            const BorderSide(color: Color(0xFF8DB4F8)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(Icons.info_outline,
                        size: 16, color: Color(0xFF5D739F)),
                    const SizedBox(width: 6),
                    const Expanded(
                      child: Text(
                        '저장 시 20분간 유효합니다. 이후 미갱신 시 대시보드에 "정보 만료"로 표시됩니다.',
                        style: TextStyle(
                          color: Color(0xFF5D739F),
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.refresh_rounded, size: 16),
                      label: const Text('취소'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF32558F),
                        side: const BorderSide(color: Color(0xFFC8D7F6)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        textStyle: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 12),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            behavior: SnackBarBehavior.floating,
                            backgroundColor: const Color(0xFF1F9D66),
                            content: const Text(
                              '응급실 현황이 업데이트되었습니다.',
                              style: TextStyle(
                                  fontWeight: FontWeight.w800),
                            ),
                            duration: const Duration(milliseconds: 1600),
                          ),
                        );
                      },
                      icon: const Icon(Icons.cloud_upload_rounded, size: 18),
                      label: const Text('현황 업데이트'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF2A66D9),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        textStyle: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.admitStatus});

  final _Admit admitStatus;

  @override
  Widget build(BuildContext context) {
    final (label, fg, bg) = switch (admitStatus) {
      _Admit.available => (
        '수용 가능',
        const Color(0xFF1E8C5D),
        const Color(0xFFE6F6EE),
      ),
      _Admit.waiting => (
        '수용 대기',
        const Color(0xFFB86A11),
        const Color(0xFFFFF2DF),
      ),
      _Admit.unavailable => (
        '수용 불가',
        const Color(0xFFB73939),
        const Color(0xFFFFE7E7),
      ),
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '우리 응급실 현황',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF102C69),
                ),
              ),
              SizedBox(height: 4),
              Text(
                '배재대학교병원 응급의학과 · 119 통합 대시보드에 실시간 송출됩니다.',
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.local_hospital_rounded, size: 16),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.child,
    this.description,
  });

  final String title;
  final String? description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFDCE6FA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              color: Color(0xFF102C69),
              fontSize: 14,
            ),
          ),
          if (description != null) ...[
            const SizedBox(height: 3),
            Text(
              description!,
              style: const TextStyle(
                fontSize: 11.5,
                color: Color(0xFF5972A6),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _AdmitChip extends StatelessWidget {
  const _AdmitChip({
    required this.status,
    required this.selected,
    required this.onTap,
  });

  final _Admit status;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (label, fg, bg, border) = switch (status) {
      _Admit.available => (
        '수용 가능',
        const Color(0xFF1E8C5D),
        const Color(0xFFE6F6EE),
        const Color(0xFFBEE8CC),
      ),
      _Admit.waiting => (
        '수용 대기',
        const Color(0xFFB86A11),
        const Color(0xFFFFF2DF),
        const Color(0xFFF1D6A1),
      ),
      _Admit.unavailable => (
        '수용 불가',
        const Color(0xFFB73939),
        const Color(0xFFFFE7E7),
        const Color(0xFFE7B8B8),
      ),
    };
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? bg : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? border : const Color(0xFFE1EAFB),
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                size: 16,
                color: selected ? fg : const Color(0xFFC3D7FF),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: selected ? fg : const Color(0xFF26406D),
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepperField extends StatelessWidget {
  const _StepperField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.max = 99,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;
  final int max;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAFF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFD5E1F8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF5972A6),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              _RoundIconButton(
                icon: Icons.remove,
                onPressed: value > 0 ? () => onChanged(value - 1) : null,
              ),
              Expanded(
                child: Center(
                  child: Text(
                    '$value',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF1A315C),
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
              _RoundIconButton(
                icon: Icons.add,
                onPressed: value < max ? () => onChanged(value + 1) : null,
              ),
            ],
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
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: enabled ? const Color(0xFFE8F1FF) : const Color(0xFFF1F5FF),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 16,
            color: enabled
                ? const Color(0xFF2A66D9)
                : const Color(0xFFB7C5E0),
          ),
        ),
      ),
    );
  }
}

class _FacilityToggle extends StatelessWidget {
  const _FacilityToggle({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: value
                ? const Color(0xFFE6F6EE)
                : const Color(0xFFF1F5FF),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: value
                  ? const Color(0xFFBEE8CC)
                  : const Color(0xFFE1EAFB),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                value
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked,
                size: 16,
                color: value
                    ? const Color(0xFF1F9D66)
                    : const Color(0xFFB7C5E0),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: value
                      ? const Color(0xFF1E8C5D)
                      : const Color(0xFF26406D),
                  fontSize: 12.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DepartmentRow extends StatelessWidget {
  const _DepartmentRow({
    required this.department,
    required this.onChanged,
  });

  final _Department department;
  final ValueChanged<_Admit> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              department.name,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: Color(0xFF1A315C),
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              department.onDutyDoctor,
              style: const TextStyle(
                color: Color(0xFF5E739D),
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
          for (final s in _Admit.values)
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: _MiniStatusChip(
                status: s,
                selected: department.status == s,
                onTap: () => onChanged(s),
              ),
            ),
        ],
      ),
    );
  }
}

class _MiniStatusChip extends StatelessWidget {
  const _MiniStatusChip({
    required this.status,
    required this.selected,
    required this.onTap,
  });

  final _Admit status;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (label, fg, bg, border) = switch (status) {
      _Admit.available => (
        '가능',
        const Color(0xFF1E8C5D),
        const Color(0xFFE6F6EE),
        const Color(0xFFBEE8CC),
      ),
      _Admit.waiting => (
        '대기',
        const Color(0xFFB86A11),
        const Color(0xFFFFF2DF),
        const Color(0xFFF1D6A1),
      ),
      _Admit.unavailable => (
        '불가',
        const Color(0xFFB73939),
        const Color(0xFFFFE7E7),
        const Color(0xFFE7B8B8),
      ),
    };
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? bg : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? border : const Color(0xFFE1EAFB),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? fg : const Color(0xFF6B82A9),
              fontWeight: FontWeight.w800,
              fontSize: 11.5,
            ),
          ),
        ),
      ),
    );
  }
}
