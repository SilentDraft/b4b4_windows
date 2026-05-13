import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _audioAlert = true;
  bool _autoStandby = false;
  bool _onlyCritical = false;
  String _selectedRegion = '대전권역';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '설정',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            color: Color(0xFF102C69),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          '알림 동작 규칙, 연동 지역, 자동 응답 정책을 구성합니다.',
          style: TextStyle(
            fontSize: 13,
            color: Color(0xFF5972A6),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: ListView(
            children: [
              _SettingsSection(
                title: '알림',
                children: [
                  _SwitchRow(
                    title: '사이렌 알림 소리',
                    description: '신규 이송 요청 도착 시 짧은 사이렌 톤이 재생됩니다.',
                    value: _audioAlert,
                    onChanged: (v) => setState(() => _audioAlert = v),
                  ),
                  _SwitchRow(
                    title: '중증 환자만 풀스크린 알림',
                    description: '중증 트리아지로 분류된 요청만 풀스크린 알림으로 표시합니다.',
                    value: _onlyCritical,
                    onChanged: (v) => setState(() => _onlyCritical = v),
                  ),
                  _SwitchRow(
                    title: '미응답 시 자동 대기 응답',
                    description:
                        '5분 이내 미응답 요청에 대해 자동으로 "수용 대기" 응답을 전송합니다.',
                    value: _autoStandby,
                    onChanged: (v) => setState(() => _autoStandby = v),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _SettingsSection(
                title: '연동 지역',
                children: [
                  _DropdownRow(
                    label: '소속 권역',
                    value: _selectedRegion,
                    items: const [
                      '대전권역',
                      '세종권역',
                      '충남권역',
                    ],
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() => _selectedRegion = v);
                    },
                  ),
                  const _StaticRow(label: '소속 병원', value: '배재대학교병원 응급의학과'),
                  const _StaticRow(label: '관리자 계정', value: '고희경 (대표)'),
                ],
              ),
              const SizedBox(height: 12),
              _SettingsSection(
                title: '시스템',
                children: [
                  const _StaticRow(label: '버전', value: 'v0.1.0 · 목업 빌드'),
                  const _StaticRow(label: '연동 채널', value: 'WebSocket · 안정'),
                  const _StaticRow(label: 'AI 요약 엔진', value: 'b4b4 Triage Mini'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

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
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    required this.description,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String description;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A315C),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: const TextStyle(
                    color: Color(0xFF5E739D),
                    fontWeight: FontWeight.w600,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeThumbColor: const Color(0xFF1F9D66),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _DropdownRow extends StatelessWidget {
  const _DropdownRow({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: Color(0xFF1A315C),
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFD2DCF2)),
                color: const Color(0xFFF7FAFF),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: value,
                  isExpanded: true,
                  items: [
                    for (final v in items)
                      DropdownMenuItem(value: v, child: Text(v)),
                  ],
                  onChanged: onChanged,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StaticRow extends StatelessWidget {
  const _StaticRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: Color(0xFF1A315C),
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Color(0xFF3D517A),
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
