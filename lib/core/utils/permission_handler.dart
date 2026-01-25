import 'package:permission_handler/permission_handler.dart';

class AppPermissions {
  // طلب إذن الوصول إلى جهات الاتصال
  static Future<bool> requestContactsPermission() async {
    final status = await Permission.contacts.request();
    
    if (status.isGranted) {
      return true;
    } else if (status.isPermanentlyDenied) {
      // إذا قام المستخدم برفض الإذن بشكل دائم، نفتح إعدادات التطبيق
      await openAppSettings();
    }
    
    return false;
  }

  // التحقق من حالة الإذن
  static Future<bool> checkContactsPermission() async {
    final status = await Permission.contacts.status;
    return status.isGranted;
  }
}
