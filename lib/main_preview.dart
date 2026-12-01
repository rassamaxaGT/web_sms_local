import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'client/logic/providers.dart';
import 'client/presentation/screens/home_screen.dart';
import 'shared/shared_models.dart';
import 'shared/storage_helper.dart';
import 'shared/theme.dart';

/// Lightweight UI preview entry point with realistic mock data.
/// Run directly in debug without needing an Android Host device:
///   flutter run -d macos -t lib/main_preview.dart
///   flutter run -d chrome -t lib/main_preview.dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDesktopStorage();
  SfxService.init();

  final container = ProviderContainer(
    overrides: [
      syncProvider.overrideWith((ref) async {}),
    ],
  );
  globalContainer = container;

  _seedMockData(container);

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: "SMS Client · UI Preview",
        themeMode: ThemeMode.dark,
        darkTheme: AppTheme.darkTheme,
        home: const HomeScreen(),
      ),
    ),
  );
}

void _seedMockData(ProviderContainer container) {
  final now = DateTime.now();
  final nowMs = now.millisecondsSinceEpoch;
  int minutesAgo(int m) => now.subtract(Duration(minutes: m)).millisecondsSinceEpoch;
  int hoursAgo(int h) => now.subtract(Duration(hours: h)).millisecondsSinceEpoch;

  // 1. Connection & SIMs
  container.read(isConnectedProvider.notifier).set(true);
  container.read(simsProvider.notifier).set(const [
    SimCardDto(subscriptionId: 1, slotIndex: 0, carrierName: "МТС"),
    SimCardDto(subscriptionId: 2, slotIndex: 1, carrierName: "Билайн"),
  ]);
  container.read(selectedSimProvider.notifier).set(1);

  // 2. Contacts (covering "Селлер" badge, overdue/today/tomorrow callbacks, call history)
  final contacts = [
    ContactDto(
      phone: "+79164821905",
      name: "Елена Соколова",
      notes: "Постоянный клиент (Селлер, ОКВЭД 47.91). Отправка через СДЭК.",
      callbackTimeMs: now.add(const Duration(hours: 2)).millisecondsSinceEpoch,
      callHistory: [
        CallRecordDto(
          timestamp: hoursAgo(3),
          comment: "Уточнила трек-номер заказа №4821",
          status: "успех",
          durationSeconds: 192,
          direction: "incoming",
        ),
        CallRecordDto(
          timestamp: hoursAgo(26),
          comment: "Просила перезвонить после обеда",
          status: "перезвон",
          durationSeconds: 65,
          direction: "outgoing",
        ),
      ],
    ),
    ContactDto(
      phone: "+79263104488",
      name: "Дмитрий Волков",
      notes: "Оптовый заказ, ждёт счёт на оплату.",
      callbackTimeMs: now.subtract(const Duration(minutes: 25)).millisecondsSinceEpoch,
      callHistory: [
        CallRecordDto(
          timestamp: hoursAgo(5),
          comment: "Не взял трубку",
          status: "ндз",
          durationSeconds: 0,
          direction: "outgoing",
        ),
      ],
    ),
    ContactDto(
      phone: "+79037712209",
      name: "ООО Вектор",
      notes: "Документы по ЭДО подписаны.",
    ),
    ContactDto(
      phone: "+79851190432",
      name: "Анна Морозова",
      notes: "Согласование доставки на завтра.",
      callbackTimeMs: now.add(const Duration(days: 1, hours: 1)).millisecondsSinceEpoch,
    ),
    ContactDto(
      phone: "+79035554433",
      name: "Иван Петров",
      notes: "Консультация по подключению тарифа.",
    ),
    ContactDto(
      phone: "+79108843120",
      name: "ИП Смирнов А.В.",
      notes: "Селлер на маркетплейсах, запрос на рассылку.",
    ),
  ];
  container.read(contactsProvider.notifier).set(contacts);

  // 3. Messages (showing grouped bubbles, dates, and multiple threads)
  container.read(allMessagesProvider.notifier).set([
    SmsMessageDto(
      id: 101,
      threadId: 1,
      address: "+79164821905",
      body: "Здравствуйте! Подскажите статус заказа №4821.",
      date: minutesAgo(42),
      isSent: false,
      subId: 1,
    ),
    SmsMessageDto(
      id: 102,
      threadId: 1,
      address: "+79164821905",
      body: "И если можно, пришлите трек-номер СДЭК.",
      date: minutesAgo(41),
      isSent: false,
      subId: 1,
    ),
    SmsMessageDto(
      id: 103,
      threadId: 1,
      address: "+79164821905",
      body: "Добрый день, Елена! Заказ уже передан в доставку.",
      date: minutesAgo(38),
      isSent: true,
      subId: 1,
    ),
    SmsMessageDto(
      id: 104,
      threadId: 1,
      address: "+79164821905",
      body: "Трек-номер: 1498203411. Отслеживание доступно на сайте.",
      date: minutesAgo(37),
      isSent: true,
      subId: 1,
    ),
    SmsMessageDto(
      id: 105,
      threadId: 1,
      address: "+79164821905",
      body: "Спасибо большое! Буду ждать курьера.",
      date: minutesAgo(12),
      isSent: false,
      subId: 1,
    ),
    SmsMessageDto(
      id: 201,
      threadId: 2,
      address: "+79263104488",
      body: "Счёт получили, сегодня оплатим до 18:00.",
      date: minutesAgo(20),
      isSent: false,
      subId: 2,
    ),
    SmsMessageDto(
      id: 301,
      threadId: 3,
      address: "+79037712209",
      body: "Акт сверки подписали в Диадок.",
      date: hoursAgo(2),
      isSent: false,
      subId: 1,
    ),
    SmsMessageDto(
      id: 401,
      threadId: 4,
      address: "+79851190432",
      body: "Жду звонка завтра после 11:00.",
      date: hoursAgo(4),
      isSent: false,
      subId: 1,
    ),
  ]);

  // 4. Unread badges & active chat selection
  container.read(unreadCountsProvider.notifier).increment("+79263104488");
  container.read(unreadCountsProvider.notifier).increment("+79263104488");
  container.read(unreadCountsProvider.notifier).increment("+79037712209");
  container.read(selectedChatIdProvider.notifier).select("+79164821905");

  // 5. Templates
  container.read(templatesProvider.notifier).set(const [
    SmsTemplateDto(
      id: "tpl-1",
      title: "Трек-номер СДЭК",
      body: "Добрый день! Ваш заказ передан в СДЭК, трек-номер: ",
    ),
    SmsTemplateDto(
      id: "tpl-2",
      title: "Напоминание о счёте",
      body: "Здравствуйте! Напоминаем об оплате счёта по договору.",
    ),
    SmsTemplateDto(
      id: "tpl-3",
      title: "Перезвон",
      body: "Не смогли до вас дозвониться. Подскажите, когда удобно пообщаться?",
    ),
  ]);

  // 6. Campaigns (so Broadcast badge & Hub are populated)
  container.read(campaignsProvider.notifier).set([
    CampaignDto(
      id: "cmp-1",
      title: "Уведомление о поступлении товара",
      createdAtMs: hoursAgo(1),
      updatedAtMs: nowMs,
      status: "running",
      templateBody: "Здравствуйте, {name}! Позиция по вашему запросу снова в наличии.",
      simMode: "round_robin",
      selectedSubIds: const [1, 2],
      items: [
        CampaignItemDto(
          id: "i1",
          phone: "+79164821905",
          name: "Елена Соколова",
          interpolatedText: "Здравствуйте, Елена! Позиция по вашему запросу снова в наличии.",
          status: "sent",
          subId: 1,
          sentAtMs: minutesAgo(15),
        ),
        CampaignItemDto(
          id: "i2",
          phone: "+79263104488",
          name: "Дмитрий Волков",
          interpolatedText: "Здравствуйте, Дмитрий! Позиция по вашему запросу снова в наличии.",
          status: "pending",
        ),
      ],
    ),
    CampaignDto(
      id: "cmp-2",
      title: "Осенняя акция для постоянных клиентов",
      createdAtMs: hoursAgo(48),
      updatedAtMs: hoursAgo(46),
      status: "completed",
      templateBody: "Специальные условия доставки до конца месяца!",
      simMode: "single",
      selectedSubIds: const [1],
      totalCount: 24,
      sentCount: 23,
      failedCount: 1,
    ),
  ]);

  // 7. System Call Logs
  container.read(callLogsProvider.notifier).set([
    CallLogEntryDto(
      id: "cl-1",
      number: "+79164821905",
      name: "Елена Соколова",
      date: hoursAgo(3),
      durationSeconds: 192,
      direction: "incoming",
      status: "успех",
    ),
    CallLogEntryDto(
      id: "cl-2",
      number: "+79263104488",
      name: "Дмитрий Волков",
      date: hoursAgo(5),
      durationSeconds: 0,
      direction: "outgoing",
      status: "ндз",
    ),
    CallLogEntryDto(
      id: "cl-3",
      number: "+79851190432",
      name: "Анна Морозова",
      date: hoursAgo(22),
      durationSeconds: 0,
      direction: "incoming",
      status: "пропущен",
    ),
  ]);

  // 8. Active Call Bar + Bluetooth Headset + Volume
  container.read(deviceVolumeProvider.notifier).set(
    const DeviceVolumeDto(
      ringVolume: 9,
      maxRingVolume: 15,
      callVolume: 5,
      maxCallVolume: 7,
      ringerMode: 2,
      isBluetoothConnected: true,
      bluetoothDeviceName: "AirPods Pro",
    ),
  );
  container.read(activeCallProvider.notifier).handleEvent({
    "type": "call_state",
    "state": "OFFHOOK",
    "number": "+79035554433",
    "isIncoming": false,
    "startedAt": now.subtract(const Duration(seconds: 105)).millisecondsSinceEpoch,
  });
}
