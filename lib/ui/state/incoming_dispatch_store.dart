import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

enum DispatchDecision { pending, accepted, standby, declined }

enum Severity { critical, urgent, stable }

extension SeverityMeta on Severity {
  String get label => switch (this) {
        Severity.critical => '중증',
        Severity.urgent => '응급',
        Severity.stable => '경증',
      };
}

class PatientSnapshot {
  const PatientSnapshot({
    required this.ageGroup,
    required this.sex,
    required this.chiefComplaint,
    required this.bp,
    required this.hr,
    required this.spo2,
    required this.rr,
    required this.bt,
    required this.consciousness,
    required this.severity,
    required this.specialtyNeeded,
  });

  final String ageGroup;
  final String sex;
  final String chiefComplaint;
  final String bp;
  final String hr;
  final String spo2;
  final String rr;
  final String bt;
  final String consciousness;
  final Severity severity;
  final String specialtyNeeded;
}

class DispatchChatMessage {
  const DispatchChatMessage({
    required this.sender,
    required this.body,
    required this.time,
    this.fromHospital = false,
    this.fromOtherHospital = false,
    this.isAi = false,
    this.isSystem = false,
    this.replyStatus,
  });

  final String sender;
  final String body;
  final String time;
  final bool fromHospital;
  final bool fromOtherHospital;
  final bool isAi;
  final bool isSystem;
  final DispatchDecision? replyStatus;
}

class RegionChannel {
  const RegionChannel({
    required this.name,
    required this.hospitals,
  });

  final String name;
  final List<String> hospitals;
}

const RegionChannel kCurrentRegion = RegionChannel(
  name: '대전권역',
  hospitals: [
    '배재대학교병원',
    '대전종합병원',
    '으뜸권역센터',
    '새빛응급의료원',
    '한마음의료센터',
  ],
);

const String kSelfHospital = '배재대학교병원';

class IncomingDispatch {
  IncomingDispatch({
    required this.id,
    required this.callsign,
    required this.crewName,
    required this.originAddress,
    required this.distanceKm,
    required this.etaMinutes,
    required this.patient,
    required this.aiSummary,
    required this.receivedAt,
    required this.messages,
    this.regionName = '대전권역',
    this.decision = DispatchDecision.pending,
    this.decisionNote = '',
    this.acknowledged = false,
  });

  final String id;
  final String callsign;
  final String crewName;
  final String originAddress;
  final double distanceKm;
  int etaMinutes;
  final PatientSnapshot patient;
  final String aiSummary;
  final DateTime receivedAt;
  final List<DispatchChatMessage> messages;
  final String regionName;

  DispatchDecision decision;
  String decisionNote;
  bool acknowledged;

  String get timeLabel {
    final h = receivedAt.hour.toString().padLeft(2, '0');
    final m = receivedAt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}

class IncomingDispatchStore {
  IncomingDispatchStore._();

  static final IncomingDispatchStore instance = IncomingDispatchStore._();

  final ValueNotifier<List<IncomingDispatch>> dispatches =
      ValueNotifier<List<IncomingDispatch>>(<IncomingDispatch>[]);

  final ValueNotifier<IncomingDispatch?> alertingDispatch =
      ValueNotifier<IncomingDispatch?>(null);

  final Random _random = Random();
  Timer? _simulationTimer;
  Timer? _etaTimer;
  int _serial = 0;
  bool _started = false;

  void startSimulation() {
    if (_started) return;
    _started = true;
    _seedInitial();
    _simulationTimer = Timer.periodic(
      const Duration(seconds: 22),
      (_) => _enqueueRandomDispatch(triggerAlert: true),
    );
    _etaTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      _tickEta();
    });
  }

  void _seedInitial() {
    _enqueueRandomDispatch(
      triggerAlert: false,
      forcedSeverity: Severity.urgent,
      forcedEta: 12,
      crewName: '대전중부 119안전센터',
      callsign: '구급1-대전중부12',
    );
    _enqueueRandomDispatch(
      triggerAlert: false,
      forcedSeverity: Severity.stable,
      forcedEta: 18,
      crewName: '서구 119안전센터',
      callsign: '구급2-서구07',
    );
    // First in-app alert fires 4s after launch.
    Timer(const Duration(seconds: 4), () {
      _enqueueRandomDispatch(
        triggerAlert: true,
        forcedSeverity: Severity.critical,
        forcedEta: 7,
        crewName: '동부 119안전센터',
        callsign: '구급1-동부03',
      );
    });
  }

  void _tickEta() {
    bool changed = false;
    for (final d in dispatches.value) {
      if (d.decision == DispatchDecision.declined) continue;
      if (d.etaMinutes > 0) {
        d.etaMinutes -= 1;
        changed = true;
      }
    }
    if (changed) {
      dispatches.value = List<IncomingDispatch>.of(dispatches.value);
    }
  }

  void _enqueueRandomDispatch({
    required bool triggerAlert,
    Severity? forcedSeverity,
    int? forcedEta,
    String? crewName,
    String? callsign,
  }) {
    _serial++;
    final now = DateTime.now();
    final Severity severity = forcedSeverity ?? _pickSeverity();
    final patient = _generatePatient(severity);
    final double distance = 2 + _random.nextDouble() * 12;
    final int eta = forcedEta ?? (5 + _random.nextInt(15));
    final String time =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    final ai = _buildAiSummary(patient);

    final dispatch = IncomingDispatch(
      id: 'D${now.microsecondsSinceEpoch}-$_serial',
      callsign: callsign ?? _pickCallsign(),
      crewName: crewName ?? _pickCrew(),
      originAddress: _pickOrigin(),
      distanceKm: distance,
      etaMinutes: eta,
      patient: patient,
      aiSummary: ai,
      receivedAt: now,
      messages: [
        DispatchChatMessage(
          sender: '시스템',
          body: '새로운 이송 요청이 도착했습니다. 환자 정보를 확인하고 수용 여부를 회신해주세요.',
          time: time,
          isSystem: true,
        ),
        DispatchChatMessage(
          sender: '119 구급대원',
          body:
              '${patient.ageGroup} ${patient.sex} 환자입니다. 주증상: ${patient.chiefComplaint}. 현재 의식 ${patient.consciousness}, 이송 시작했습니다.',
          time: time,
        ),
        DispatchChatMessage(
          sender: '119 구급대원',
          body:
              '[바이탈] BP ${patient.bp} · HR ${patient.hr} · SpO₂ ${patient.spo2} · RR ${patient.rr} · BT ${patient.bt}',
          time: time,
        ),
        DispatchChatMessage(
          sender: 'AI 트리아지',
          body: ai,
          time: time,
          isAi: true,
        ),
      ],
    );

    dispatches.value = [dispatch, ...dispatches.value];
    if (triggerAlert) {
      alertingDispatch.value = dispatch;
    }
    _scheduleOtherHospitalResponses(dispatch);
  }

  void _scheduleOtherHospitalResponses(IncomingDispatch dispatch) {
    final others = kCurrentRegion.hospitals
        .where((h) => h != kSelfHospital)
        .toList(growable: false);
    final int responders = 1 + _random.nextInt(2);
    final shuffled = List<String>.of(others)..shuffle(_random);
    for (int i = 0; i < responders && i < shuffled.length; i++) {
      final hospital = shuffled[i];
      final int delayMs = 2200 + i * 1400 + _random.nextInt(900);
      Timer(Duration(milliseconds: delayMs), () {
        final stillExists = _findById(dispatch.id) != null;
        if (!stillExists) return;
        final double roll = _random.nextDouble();
        final DispatchDecision status;
        final String body;
        if (roll < 0.45) {
          status = DispatchDecision.accepted;
          body = '수용 가능 · 베드 ${_random.nextInt(3) + 1}병상 확보 완료';
        } else if (roll < 0.75) {
          status = DispatchDecision.standby;
          body =
              '수용 대기 · 처치실 정리 후 ${_random.nextInt(8) + 5}분 내 수용 예상';
        } else {
          status = DispatchDecision.declined;
          body = '수용 불가 · 만실 / 해당 전문과목 가용 불가';
        }
        final now = DateTime.now();
        final time =
            '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
        dispatch.messages.add(DispatchChatMessage(
          sender: '$hospital 응급실',
          body: body,
          time: time,
          fromOtherHospital: true,
          replyStatus: status,
        ));
        dispatches.value = List<IncomingDispatch>.of(dispatches.value);
      });
    }
  }

  void dismissAlert() {
    alertingDispatch.value = null;
  }

  void acknowledge(String id) {
    final d = _findById(id);
    if (d == null) return;
    d.acknowledged = true;
    dispatches.value = List<IncomingDispatch>.of(dispatches.value);
  }

  void respond(
    String id,
    DispatchDecision decision, {
    String note = '',
    int? minutesUntilReady,
    int? bayNumber,
  }) {
    final d = _findById(id);
    if (d == null) return;
    d.decision = decision;
    d.decisionNote = note;
    final now = DateTime.now();
    final time =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final String body = switch (decision) {
      DispatchDecision.accepted => _composeAcceptedBody(
          note: note, bayNumber: bayNumber),
      DispatchDecision.standby => _composeStandbyBody(
          note: note, minutesUntilReady: minutesUntilReady),
      DispatchDecision.declined =>
        _composeDeclinedBody(note: note),
      DispatchDecision.pending => '',
    };
    if (body.isNotEmpty) {
      d.messages.add(DispatchChatMessage(
        sender: '$kSelfHospital 응급실',
        body: body,
        time: time,
        fromHospital: true,
        replyStatus: decision,
      ));
    }
    if (decision == DispatchDecision.accepted) {
      Timer(const Duration(seconds: 3), () {
        d.messages.add(DispatchChatMessage(
          sender: '119 구급대원',
          body: '수용 확인 감사합니다. 예상 도착 ${d.etaMinutes}분 전후입니다.',
          time:
              '${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')}',
        ));
        dispatches.value = List<IncomingDispatch>.of(dispatches.value);
      });
    }
    dispatches.value = List<IncomingDispatch>.of(dispatches.value);
  }

  void sendHospitalMessage(String id, String text) {
    final d = _findById(id);
    if (d == null) return;
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final now = DateTime.now();
    d.messages.add(DispatchChatMessage(
      sender: '$kSelfHospital 응급실',
      body: trimmed,
      time:
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
      fromHospital: true,
    ));
    dispatches.value = List<IncomingDispatch>.of(dispatches.value);
    // Simulate paramedic reply.
    Timer(Duration(seconds: 2 + _random.nextInt(3)), () {
      final replies = [
        '확인했습니다. 추가로 전달드릴 사항 정리 중입니다.',
        '알겠습니다. 도착 전 정맥로 추가 확보하겠습니다.',
        '네, 산소 5L/min로 유지 중입니다. 도착까지 ${d.etaMinutes}분 남았습니다.',
        '환자 호흡 안정적입니다. 추가 변동 시 즉시 보고드리겠습니다.',
      ];
      d.messages.add(DispatchChatMessage(
        sender: '119 구급대원',
        body: replies[_random.nextInt(replies.length)],
        time:
            '${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')}',
      ));
      dispatches.value = List<IncomingDispatch>.of(dispatches.value);
    });
  }

  String _composeAcceptedBody({required String note, int? bayNumber}) {
    final bay = bayNumber == null ? '베드 확보 완료' : '베드 $bayNumber병상 확보';
    final tail = note.isEmpty ? '도착 즉시 처치 가능합니다.' : note;
    return '수용 가능 · $bay. $tail';
  }

  String _composeStandbyBody({
    required String note,
    int? minutesUntilReady,
  }) {
    final eta = minutesUntilReady == null
        ? '잠시 후 수용 가능 예정'
        : '$minutesUntilReady분 후 수용 가능 예정';
    final tail = note.isEmpty ? '' : ' · $note';
    return '수용 대기 · $eta$tail';
  }

  String _composeDeclinedBody({required String note}) {
    if (note.isEmpty) {
      return '수용 불가 · 인근 병원 이송 권고드립니다.';
    }
    return '수용 불가 · $note';
  }

  IncomingDispatch? _findById(String id) {
    for (final d in dispatches.value) {
      if (d.id == id) return d;
    }
    return null;
  }

  Severity _pickSeverity() {
    final roll = _random.nextDouble();
    if (roll < 0.25) return Severity.critical;
    if (roll < 0.65) return Severity.urgent;
    return Severity.stable;
  }

  PatientSnapshot _generatePatient(Severity severity) {
    final ageGroups = ['40대', '50대', '60대', '70대', '30대', '80대'];
    final sexes = ['남', '여'];
    final complaints = switch (severity) {
      Severity.critical => [
          '심정지 후 자발순환 회복',
          '교통사고 다발성 외상',
          '뇌출혈 의심 의식저하',
          '심근경색 의심 흉통',
        ],
      Severity.urgent => [
          '뇌졸중 의심 편마비',
          '복통 + 발열 + 구토',
          '낙상으로 인한 골절 의심',
          '호흡곤란 + SpO₂ 저하',
          '저혈당 의식변화',
        ],
      Severity.stable => [
          '경미 외상 열상',
          '두통 + 어지럼',
          '가벼운 화상',
          '경미한 발열',
        ],
    };
    final specialty = switch (severity) {
      Severity.critical => [
          '신경외과',
          '흉부외과',
          '외상외과',
          '심혈관내과',
        ],
      Severity.urgent => [
          '신경과',
          '소화기내과',
          '정형외과',
          '응급의학과',
        ],
      Severity.stable => [
          '응급의학과',
          '내과',
          '외과',
        ],
    };
    final consciousness = switch (severity) {
      Severity.critical => _random.nextBool() ? 'U (무반응)' : 'P (통증반응)',
      Severity.urgent => _random.nextBool() ? 'V (음성반응)' : 'A (명료)',
      Severity.stable => 'A (명료)',
    };
    final bpSys = switch (severity) {
      Severity.critical => 70 + _random.nextInt(40),
      Severity.urgent => 95 + _random.nextInt(40),
      Severity.stable => 110 + _random.nextInt(25),
    };
    final bpDia = bpSys - (35 + _random.nextInt(15));
    final hr = switch (severity) {
      Severity.critical => 40 + _random.nextInt(20) + _random.nextInt(80),
      Severity.urgent => 90 + _random.nextInt(35),
      Severity.stable => 70 + _random.nextInt(20),
    };
    final spo2 = switch (severity) {
      Severity.critical => 80 + _random.nextInt(10),
      Severity.urgent => 90 + _random.nextInt(6),
      Severity.stable => 96 + _random.nextInt(3),
    };
    final rr = switch (severity) {
      Severity.critical => 26 + _random.nextInt(8),
      Severity.urgent => 20 + _random.nextInt(6),
      Severity.stable => 14 + _random.nextInt(5),
    };
    final bt = (36.0 + _random.nextDouble() * 2.5).toStringAsFixed(1);

    return PatientSnapshot(
      ageGroup: ageGroups[_random.nextInt(ageGroups.length)],
      sex: sexes[_random.nextInt(sexes.length)],
      chiefComplaint: complaints[_random.nextInt(complaints.length)],
      bp: '$bpSys/$bpDia',
      hr: '$hr bpm',
      spo2: '$spo2%',
      rr: '$rr/min',
      bt: '$bt°C',
      consciousness: consciousness,
      severity: severity,
      specialtyNeeded: specialty[_random.nextInt(specialty.length)],
    );
  }

  String _pickCallsign() {
    final units = ['대전중부12', '서구07', '동부03', '유성11', '대덕05', '둔산09'];
    return '구급${_random.nextInt(3) + 1}-${units[_random.nextInt(units.length)]}';
  }

  String _pickCrew() {
    const names = [
      '대전중부 119안전센터',
      '서구 119안전센터',
      '동부 119안전센터',
      '유성 119안전센터',
      '대덕 119안전센터',
    ];
    return names[_random.nextInt(names.length)];
  }

  String _pickOrigin() {
    const places = [
      '대전 서구 둔산동 일대',
      '대전 유성구 봉명동 사거리',
      '대전 동구 가양동 인근',
      '대전 중구 대흥동 주민센터 앞',
      '대전 대덕구 송촌동',
    ];
    return places[_random.nextInt(places.length)];
  }

  String _buildAiSummary(PatientSnapshot p) {
    final urgency = switch (p.severity) {
      Severity.critical =>
        '활력 징후 불안정 · 즉각적 응급처치 필요. ${p.specialtyNeeded} 가용 필수.',
      Severity.urgent =>
        '활력 징후 경계 범위. ${p.specialtyNeeded} 협진 준비 권고.',
      Severity.stable =>
        '활력 징후 안정. 일반 응급 처치로 대응 가능.',
    };
    return '${p.ageGroup} ${p.sex}, 주증상 "${p.chiefComplaint}". '
        'BP ${p.bp}, HR ${p.hr}, SpO₂ ${p.spo2}, 의식 ${p.consciousness}. '
        '$urgency';
  }

  void disposeSimulation() {
    _simulationTimer?.cancel();
    _etaTimer?.cancel();
    _started = false;
  }
}
