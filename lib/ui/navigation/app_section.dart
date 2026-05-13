import 'package:flutter/material.dart';

enum AppSection { incoming, chat, status, history, alerts, settings }

extension AppSectionMeta on AppSection {
  String get title => switch (this) {
        AppSection.incoming => '수신 이송',
        AppSection.chat => '대화방',
        AppSection.status => '우리 응급실',
        AppSection.history => '이송 기록',
        AppSection.alerts => '알림',
        AppSection.settings => '설정',
      };

  IconData get icon => switch (this) {
        AppSection.incoming => Icons.airport_shuttle_rounded,
        AppSection.chat => Icons.chat_bubble_outline_rounded,
        AppSection.status => Icons.local_hospital_outlined,
        AppSection.history => Icons.history_rounded,
        AppSection.alerts => Icons.notifications_none_rounded,
        AppSection.settings => Icons.settings_outlined,
      };
}
