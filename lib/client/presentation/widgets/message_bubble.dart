import 'package:flutter/material.dart';
import 'package:flutter_linkify/flutter_linkify.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:android_host/shared/shared_models.dart';
import '../../../shared/theme.dart';

class MessageBubble extends StatelessWidget {
  final SmsMessageDto message;
  final String? simName;
  final bool isFirstInGroup;
  final bool isLastInGroup;

  const MessageBubble({
    super.key,
    required this.message,
    this.simName,
    this.isFirstInGroup = true,
    this.isLastInGroup = true,
  });

  @override
  Widget build(BuildContext context) {
    final isMe = message.isSent;
    final bottomPadding = isLastInGroup ? 10.0 : 3.0;
    const radiusLarge = Radius.circular(18);
    const radiusSmall = Radius.circular(5);

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxBubbleWidth = (constraints.maxWidth * 0.74).clamp(180.0, 560.0);

        return Padding(
          padding: EdgeInsets.only(bottom: bottomPadding),
          child: Align(
            alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              constraints: BoxConstraints(maxWidth: maxBubbleWidth),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isMe ? AppColors.msgSent : AppColors.msgReceived,
                borderRadius: BorderRadius.only(
                  topLeft: isMe
                      ? radiusLarge
                      : (isFirstInGroup ? radiusLarge : radiusSmall),
                  topRight: isMe
                      ? (isFirstInGroup ? radiusLarge : radiusSmall)
                      : radiusLarge,
                  bottomLeft: isMe
                      ? radiusLarge
                      : (isLastInGroup ? radiusSmall : radiusSmall),
                  bottomRight: isMe
                      ? (isLastInGroup ? radiusSmall : radiusSmall)
                      : radiusLarge,
                ),
              ),
              child: Column(
                crossAxisAlignment:
                    isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Linkify(
                    text: message.body,
                    onOpen: (link) => launchUrl(Uri.parse(link.url)),
                    style: TextStyle(
                      color: isMe ? Colors.white : AppColors.textPrimary,
                      fontSize: 14.5,
                      height: 1.38,
                    ),
                    linkStyle: TextStyle(
                      color: isMe ? Colors.white : AppColors.accentLight,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  if (isLastInGroup || simName != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (simName != null) ...[
                          Text(
                            simName!,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                              color: isMe
                                  ? Colors.white.withValues(alpha: 0.72)
                                  : AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            " · ",
                            style: TextStyle(
                              fontSize: 10.5,
                              color: isMe
                                  ? Colors.white.withValues(alpha: 0.55)
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                        Text(
                          _formatTime(message.date),
                          style: TextStyle(
                            fontSize: 10.5,
                            fontFeatures: AppColors.tabularFigures,
                            color: isMe
                                ? Colors.white.withValues(alpha: 0.72)
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _formatTime(int ms) {
    final dt = DateTime.fromMillisecondsSinceEpoch(ms);
    return "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
  }
}
