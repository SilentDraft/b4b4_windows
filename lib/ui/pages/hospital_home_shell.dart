import 'package:flutter/material.dart';

import '../navigation/app_section.dart';
import '../widgets/hospital_navigation_bar.dart';
import '../widgets/incoming_overlay.dart';
import 'alerts_page.dart';
import 'dispatch_chat_page.dart';
import 'er_status_page.dart';
import 'history_page.dart';
import 'incoming_dispatch_page.dart';
import 'settings_page.dart';

class HospitalHomeShell extends StatefulWidget {
  const HospitalHomeShell({super.key});

  @override
  State<HospitalHomeShell> createState() => _HospitalHomeShellState();
}

class _HospitalHomeShellState extends State<HospitalHomeShell> {
  AppSection _selectedSection = AppSection.incoming;
  String? _selectedDispatchId;

  void _selectSection(AppSection section) {
    setState(() {
      _selectedSection = section;
    });
  }

  void _openChatFor(String dispatchId) {
    setState(() {
      _selectedDispatchId = dispatchId;
      _selectedSection = AppSection.chat;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double panelWidth = constraints.maxWidth >= 1440
                ? 1440
                : constraints.maxWidth * 0.97;
            final double panelHeight = constraints.maxHeight >= 920
                ? 920
                : constraints.maxHeight * 0.96;

            return Center(
              child: Stack(
                children: [
                  Container(
                    width: panelWidth,
                    height: panelHeight,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x330B1C40),
                          blurRadius: 36,
                          offset: Offset(0, 20),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: Row(
                        children: [
                          HospitalNavigationBar(
                            selectedSection: _selectedSection,
                            onSectionChanged: _selectSection,
                          ),
                          Expanded(
                            child: Container(
                              color: Colors.white,
                              padding: const EdgeInsets.fromLTRB(
                                  24, 20, 24, 16),
                              child: _buildBody(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: IgnorePointer(
                      ignoring: false,
                      child: IncomingOverlay(
                        onOpenChat: (id) {
                          _openChatFor(id);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody() {
    return switch (_selectedSection) {
      AppSection.incoming => IncomingDispatchPage(
          onOpenChat: _openChatFor,
        ),
      AppSection.chat => DispatchChatPage(
          initialDispatchId: _selectedDispatchId,
        ),
      AppSection.status => const ErStatusPage(),
      AppSection.history => const HistoryPage(),
      AppSection.alerts => const AlertsPage(),
      AppSection.settings => const SettingsPage(),
    };
  }
}
