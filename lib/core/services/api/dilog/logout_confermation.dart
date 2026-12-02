import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

import '../../../../features/auth/data/repositories/auth_repository.dart';
import '../../../../routes/app_routes.dart';
import '../../../utils/local_storage/storage_helper.dart';

// --- Function to Display the Modal ---
void showLogoutConfirmationDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: true, // User can tap outside to close
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.0),
        ),
        elevation: 0,
        backgroundColor: context.theme.cardColor,
        child: const LogoutConfirmationContent(),
      );
    },
  );
}

// --- The Widget Containing the Lottie Animation and Text ---
class LogoutConfirmationContent extends StatefulWidget {
  const LogoutConfirmationContent({super.key});

  @override
  State<LogoutConfirmationContent> createState() =>
      _LogoutConfirmationContentState();
}

class _LogoutConfirmationContentState extends State<LogoutConfirmationContent> {
  bool _isLoading = false;

  void _performLogout() async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
    });

    try {
      final authRepo = Get.isRegistered<AuthRepository>()
          ? Get.find<AuthRepository>()
          : Get.put(AuthRepository());
      await authRepo.logout();
    } catch (e) {
      debugPrint('Logout error: $e');
    } finally {
      FocusManager.instance.primaryFocus?.unfocus();
      await StorageHelper.clearUserData();
      if (mounted) {
        Navigator.of(context).pop();
      }
      Get.offAllNamed(AppRoutes.auth);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isLoading,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // 1. Lottie Animation
            SizedBox(
              height: 150,
              width: 150,
              child: Lottie.asset(
                'assets/lottie/Log out.json',
                repeat: false,
                animate: true,
                fit: BoxFit.contain,
              ),
            ),

            const SizedBox(height: 20),

            // 2. Title
            Text(
              'logout_confirmation_title'.tr,
              textAlign: TextAlign.center,
              style: context.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            // 3. Message
            Text(
              'logout_confirmation_message'.tr,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium,
            ),

            const SizedBox(height: 30),

            // 4. Action Buttons (Row for two buttons: Cancel and Logout)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Cancel Button
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      side: BorderSide(
                        color: context.theme.dividerColor,
                      ),
                    ),
                    onPressed: _isLoading
                        ? null
                        : () {
                            Navigator.of(context).pop();
                          },
                    child: Text(
                      'cancel'.tr,
                      style: context.textTheme.labelLarge,
                    ),
                  ),
                ),

                const SizedBox(width: 15),

                // Logout Button (Primary Action)
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: _isLoading ? null : _performLogout,
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'logout'.tr,
                            style: context.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
