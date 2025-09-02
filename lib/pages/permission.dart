import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  /// Request necessary permissions for media access
  static Future<bool> requestMediaPermissions() async {
    bool granted = true;

    // ✅ For Android 13+ granular permissions
    if (await Permission.photos.isDenied || await Permission.photos.isRestricted) {
      var status = await Permission.photos.request();
      if (!status.isGranted) granted = false;
    }

    if (await Permission.videos.isDenied || await Permission.videos.isRestricted) {
      var status = await Permission.videos.request();
      if (!status.isGranted) granted = false;
    }

    // ✅ For Android 7–12 fallback
    if (await Permission.storage.isDenied || await Permission.storage.isRestricted) {
      var status = await Permission.storage.request();
      if (!status.isGranted) granted = false;
    }

    // ✅ If user permanently denied any permission
    if (await Permission.photos.isPermanentlyDenied ||
        await Permission.videos.isPermanentlyDenied ||
        await Permission.storage.isPermanentlyDenied) {
      // Opens app settings so user can enable manually
      await openAppSettings();
      granted = false;
    }

    return granted;
  }
}
