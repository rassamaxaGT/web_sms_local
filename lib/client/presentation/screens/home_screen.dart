import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../logic/providers.dart';
import '../widgets/chat_sidebar.dart';
import '../views/client_card_view.dart';
import '../views/broadcast/broadcast_hub_view.dart';
import '../views/call_log/call_log_view.dart';
import '../views/contractor/contractor_lookup_dialog.dart';
import '../../../shared/theme.dart';
import 'login_screen.dart';

import '../widgets/active_call_bar.dart';
import '../../utils/selection_manager.dart';
import '../../utils/copy_helper.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    super.dispose();
  }

  bool _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    final isCtrl = HardwareKeyboard.instance.isControlPressed ||
        HardwareKeyboard.instance.isMetaPressed;
    final isShift = HardwareKeyboard.instance.isShiftPressed;

    if (isCtrl && isShift) {
      if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
        _adjustVolume(up: true);
        return true;
      } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
        _adjustVolume(up: false);
        return true;
      }
    } else if (isCtrl &&
        !isShift &&
        (event.logicalKey == LogicalKeyboardKey.keyC ||
            event.logicalKey == LogicalKeyboardKey.insert)) {
      if (!isFocusedOnEditableTextWithSelection()) {
        final text = WebSelectionManager.selectedText;
        if (text != null && text.isNotEmpty) {
          copyToClipboard(text);
          return true;
        }
      }
    }
    return false;
  }

  void _adjustVolume({required bool up}) {
    final activeCall = ref.read(activeCallProvider);
    final inCallDialogue = activeCall.isInCall && activeCall.callStatus != 'RINGING';

    if (inCallDialogue) {
      if (up) {
        ref.read(deviceVolumeProvider.notifier).callVolumeUp();
      } else {
        ref.read(deviceVolumeProvider.notifier).callVolumeDown();
      }
    } else {
      if (up) {
        ref.read(deviceVolumeProvider.notifier).ringVolumeUp();
      } else {
        ref.read(deviceVolumeProvider.notifier).ringVolumeDown();
      }
    }
    SfxService.playSent();
    _showVolumeFeedback(inCallDialogue);
  }

  void _showVolumeFeedback(bool inCallDialogue) {
    if (!mounted) return;
    final vol = ref.read(deviceVolumeProvider);
    final isRingingOrIdle = !inCallDialogue;
    final currentVal = isRingingOrIdle ? vol.ringVolume : vol.callVolume;
    final maxVal = isRingingOrIdle ? vol.maxRingVolume : vol.maxCallVolume;
    final percent = maxVal > 0 ? ((currentVal / maxVal) * 100).round() : 0;
    final isMuted = isRingingOrIdle && vol.isMuted;

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              inCallDialogue
                  ? Icons.phone_in_talk_rounded
                  : (isMuted ? Icons.notifications_off_rounded : Icons.notifications_active_rounded),
              color: isMuted ? AppColors.warning : AppColors.accentLight,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                inCallDialogue
                    ? "Громкость разговора: $currentVal/$maxVal ($percent%)"
                    : "Громкость звонка: $currentVal/$maxVal ($percent%)",
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        duration: const Duration(milliseconds: 1200),
        behavior: SnackBarBehavior.floating,
        width: 320,
        backgroundColor: AppColors.cardBgSolid,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 1. Sleek WebSocket/HTTP data synchronizer trigger
    ref.watch(syncProvider);

    // 2. Local disconnection auto-recovery
    ref.listen<bool>(isConnectedProvider, (previous, connected) {
      if (previous == true && connected == false) {
        _handleDisconnect(context, ref);
      }
    });

    final viewMode = ref.watch(activeViewModeProvider);
    final selectedChat = ref.watch(selectedChatIdProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SelectionArea(
        onSelectionChanged: WebSelectionManager.onSelectionChanged,
        child: Column(
          children: [
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              child: const ActiveCallBar(),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isCompact = constraints.maxWidth < 860;
                  final showSidebar = viewMode == AppViewMode.chats &&
                      (!isCompact || selectedChat == null);
                  final showDetail = viewMode != AppViewMode.chats ||
                      !isCompact ||
                      selectedChat != null;

                  return Row(
                    children: [
                      // Apple-style Left Navigation Rail
                      _buildNavigationRail(viewMode, selectedChat),

                      // Client List Sidebar (only in Chats mode, or when no chat selected on compact)
                      if (showSidebar)
                        SizedBox(
                          width: isCompact ? constraints.maxWidth - 64 : 328,
                          child: const ChatSidebar(),
                        ),

                      // Right Main Panel
                      if (showDetail)
                        Expanded(
                          child: Column(
                            children: [
                              if (isCompact &&
                                  viewMode == AppViewMode.chats &&
                                  selectedChat != null)
                                Container(
                                  height: 44,
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  decoration: const BoxDecoration(
                                    color: AppColors.railBg,
                                    border: Border(
                                      bottom: BorderSide(color: AppColors.border, width: 1),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      TextButton.icon(
                                        onPressed: () => ref
                                            .read(selectedChatIdProvider.notifier)
                                            .select(null),
                                        icon: const Icon(
                                          Icons.arrow_back_ios_new_rounded,
                                          size: 15,
                                          color: AppColors.accentLight,
                                        ),
                                        label: const Text(
                                          "Сообщения",
                                          style: TextStyle(
                                            color: AppColors.accentLight,
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              Expanded(
                                child: viewMode == AppViewMode.broadcast
                                    ? const BroadcastHubView()
                                    : viewMode == AppViewMode.callLog
                                        ? const CallLogView()
                                        : selectedChat == null
                                            ? const EmptyChatState()
                                            : ClientCardView(phone: selectedChat),
                              ),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavigationRail(AppViewMode viewMode, String? selectedChat) {
    final unreadCounts = ref.watch(unreadCountsProvider);
    final unreadTotal = unreadCounts.values.fold<int>(0, (sum, c) => sum + c);
    final campaigns = ref.watch(campaignsProvider);
    final runningCount = campaigns.where((c) => c.status == 'running').length;
    final vol = ref.watch(deviceVolumeProvider);

    final isMuted = vol.isMuted;
    final percent = vol.maxRingVolume > 0
        ? ((vol.ringVolume / vol.maxRingVolume) * 100).round()
        : 0;
    final hasAudioDevice = vol.isBluetoothConnected || vol.isWiredHeadsetConnected;
    final isBt = vol.isBluetoothConnected;
    final audioDeviceName = isBt
        ? (vol.bluetoothDeviceName.isNotEmpty ? vol.bluetoothDeviceName : "Bluetooth гарнитура")
        : "Проводная гарнитура";

    return Container(
      width: 64,
      decoration: const BoxDecoration(
        color: AppColors.railBg,
        border: Border(
          right: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 14),
            _RailNavButton(
              icon: Icons.chat_bubble_rounded,
              tooltip: "Сообщения",
              isActive: viewMode == AppViewMode.chats,
              badgeCount: unreadTotal,
              badgeColor: AppColors.error,
              onTap: () {
                ref.read(activeViewModeProvider.notifier).set(AppViewMode.chats);
              },
            ),
            const SizedBox(height: 8),
            _RailNavButton(
              icon: Icons.campaign_rounded,
              tooltip: "Массовые рассылки",
              isActive: viewMode == AppViewMode.broadcast,
              badgeCount: runningCount,
              badgeColor: AppColors.success,
              onTap: () {
                ref.read(activeViewModeProvider.notifier).set(AppViewMode.broadcast);
                ref.read(selectedChatIdProvider.notifier).select(null);
              },
            ),
            const SizedBox(height: 8),
            _RailNavButton(
              icon: Icons.phone_in_talk_rounded,
              tooltip: "Журнал звонков",
              isActive: viewMode == AppViewMode.callLog,
              onTap: () {
                ref.read(activeViewModeProvider.notifier).set(AppViewMode.callLog);
                ref.read(selectedChatIdProvider.notifier).select(null);
                ref.read(callLogsProvider.notifier).load();
              },
            ),
            const SizedBox(height: 8),
            _RailNavButton(
              icon: Icons.domain_verification_rounded,
              tooltip: "Проверка контрагента (Т-Банк / ОКВЭД)",
              isActive: false,
              onTap: () => ContractorLookupDialog.show(context),
            ),

            const Spacer(),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Divider(color: AppColors.border, height: 1),
            ),

            if (hasAudioDevice) ...[
              _RailNavButton(
                icon: isBt ? Icons.bluetooth_audio_rounded : Icons.headphones_rounded,
                tooltip: "Подключено: $audioDeviceName\nНажмите для настройки звука",
                isActive: false,
                iconColor: isBt ? AppColors.bluetoothLight : AppColors.success,
                onTap: () => showPhoneVolumeDialog(context, ref),
              ),
              const SizedBox(height: 6),
            ],

            _RailNavButton(
              icon: isMuted
                  ? Icons.notifications_off_rounded
                  : Icons.notifications_active_rounded,
              tooltip: "Громкость телефона: $percent% (${vol.ringVolume}/${vol.maxRingVolume})",
              isActive: false,
              iconColor: isMuted ? AppColors.warning : AppColors.textSecondary,
              onTap: () => showPhoneVolumeDialog(context, ref),
            ),
            const SizedBox(height: 6),

            _RailNavButton(
              icon: SfxService.isSoundEnabled
                  ? Icons.volume_up_rounded
                  : Icons.volume_off_rounded,
              tooltip: SfxService.isSoundEnabled ? "Звук интерфейса: Вкл" : "Звук интерфейса: Выкл",
              isActive: false,
              iconColor: SfxService.isSoundEnabled
                  ? AppColors.success
                  : AppColors.textSecondary,
              onTap: () {
                setState(() {
                  SfxService.toggleSound(!SfxService.isSoundEnabled);
                });
                SfxService.playSent();
              },
            ),
            const SizedBox(height: 14),
          ],
        ),
      ),
    );
  }

  void _handleDisconnect(BuildContext context, WidgetRef ref) {
    ref.read(serverUrlProvider.notifier).set(null);
    ref.read(passwordProvider.notifier).set(null);
    ref.read(allMessagesProvider.notifier).set([]);
    ref.read(simsProvider.notifier).set([]);
    ref.read(selectedChatIdProvider.notifier).select(null);
    ref.read(selectedSimProvider.notifier).set(null);
    ref.read(searchQueryProvider.notifier).set("");

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "Связь потеряна. Сервер недоступен.",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: AppColors.error,
        duration: Duration(seconds: 5),
      ),
    );

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }
}

// Beautiful Empty state shown when no chat is active
class EmptyChatState extends StatelessWidget {
  const EmptyChatState({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: Stack(
        children: [
          // Elegant dot pattern backdrop
          const Positioned.fill(
            child: CustomPaint(painter: DotPatternPainter()),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: AppColors.msgSent.withValues(alpha: 0.4),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.border, width: 1),
                    ),
                    child: Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 64,
                      color: AppColors.textSecondary.withValues(alpha: 0.5),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    "Выберите чат для начала общения",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.3,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Все ваши SMS-переписки защищены сквозным локальным шифрованием.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RailNavButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool isActive;
  final VoidCallback onTap;
  final int badgeCount;
  final Color badgeColor;
  final Color? iconColor;

  const _RailNavButton({
    required this.icon,
    required this.tooltip,
    required this.isActive,
    required this.onTap,
    this.badgeCount = 0,
    this.badgeColor = AppColors.accent,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      waitDuration: const Duration(milliseconds: 400),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.accent.withValues(alpha: 0.16)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: isActive
                      ? AppColors.accentLight
                      : (iconColor ?? AppColors.textSecondary),
                ),
              ),
            ),
          ),
          if (badgeCount > 0)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(9),
                ),
                alignment: Alignment.center,
                child: Text(
                  badgeCount > 99 ? "99+" : "$badgeCount",
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    fontFeatures: AppColors.tabularFigures,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
