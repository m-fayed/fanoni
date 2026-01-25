import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sanaa_artl/core/themes/app_colors.dart';
import 'package:sanaa_artl/core/localization/app_localizations.dart';
import 'package:sanaa_artl/features/settings/controllers/theme_provider.dart';
import 'package:sanaa_artl/features/home/views/widgets/ads_banner.dart';
import '../controllers/chat_provider.dart';
import '../models/chat_model.dart';
import 'chat_page.dart';
import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import 'package:sanaa_artl/core/utils/permission_handler.dart' as app_permissions;

class ChatHubView extends StatefulWidget {
  const ChatHubView({super.key});

  @override
  State<ChatHubView> createState() => _ChatHubViewState();
}

class _ChatHubViewState extends State<ChatHubView> {
  String _activeFilter = 'all';
  
// دالة للتعامل مع الضغط على زر إضافة محادثة جديدة
Future<void> _handleAddChat() async {
  // التحقق أولاً من حالة الإذن
  var status = await Permission.contacts.status;
  
  if (status.isDenied) {
    // إذا لم يتم منح الإذن بعد، نطلبه
    status = await Permission.contacts.request();
  }

  if (status.isGranted) {
    // إذا تم منح الإذن، قم بتحميل جهات الاتصال
    if (mounted) {
      context.read<ChatProvider>().loadAvailableUsers();
      // يمكنك فتح شاشة إضافة محادثة جديدة هنا
      // Navigator.push(...);
    }
  } else if (status.isPermanentlyDenied) {
    // إذا تم رفض الإذن بشكل دائم، افتح إعدادات التطبيق
    if (mounted) {
      await openAppSettings();
    }
  } else {
    // إذا تم رفض الإذن، عرض رسالة للمستخدم
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يجب منح إذن الوصول إلى جهات الاتصال للمتابعة'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }
}

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChatProvider>().loadConversations();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;
    final primaryColor = AppColors.getPrimaryColor(isDark);
    final textColor = AppColors.getTextColor(isDark);

    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(child: AdsBanner()),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.chat_bubble_outline,
                    color: primaryColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  context.tr('direct_chats'),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                    fontFamily: 'Tajawal',
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: _handleAddChat, // تم تحديث هذا السطر
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add, color: Colors.white, size: 18),
                        SizedBox(width: 4),
                        Icon(
                          Icons.person_add_alt_1,
                          color: Colors.white,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // ... بقية الكود ...
      ],
    );
  }
  
  // ... الدوال الأخرى تبقى كما هي ...
}
