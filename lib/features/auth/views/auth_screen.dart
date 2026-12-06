import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui';
import 'package:get/get.dart';
import '../../../core/widgets/buttons/custom_button.dart';
import '../../../core/widgets/inputs/custom_text_field.dart';
import '../../../routes/app_routes.dart';
import '../controllers/auth_controller.dart';
import '../../../core/services/api/endpoints.dart';

// Jivonex Brand Palette (60-30-10 Logo Color System — scoped to Login Screen)
const Color _kBrandPrimary = Color(
  0xFF10243C,
); // 60% Primary Deep Navy (Logo "J" Mark)
const Color _kBrandPrimaryLight = Color(
  0xFF1B3D63,
); // Elevated Navy for button/header depth
const Color _kBrandHeaderTeal = Color(
  0xFF146B78,
); // Subtle Navy-Teal blend for header bottom-right
const Color _kBrandSecondary = Color(
  0xFF18B7BB,
); // 30% Secondary Vibrant Teal (Logo Right Shapes)
const Color _kBrandSecondaryDark = Color(
  0xFF0E9498,
); // Accessible Dark Teal for links & checkboxes on white
const Color _kBrandTertiary = Color(
  0xFFFBAE52,
); // 10% Accent Warm Amber (Logo Top Triangle)

class AuthScreen extends GetView<AuthController> {
  const AuthScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    return Scaffold(
      backgroundColor:
          Colors.white, // Clean white page background matching mockup
      body: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        behavior: HitTestBehavior.translucent,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Curved Gradient Banner with Custom Illustrations
              Stack(
                children: [
                  ClipPath(
                    clipper: HeaderCurveClipper(),
                    child: Container(
                      height: 340,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            _kBrandPrimary, // Deep Brand Navy (#10243C)
                            _kBrandPrimaryLight, // Mid Navy transition (#1B3D63)
                            _kBrandHeaderTeal, // Subtle Brand Teal undertone (#146B78)
                          ],
                          stops: [0.0, 0.68, 1.0],
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: HeaderIllustrationsPainter(),
                            ),
                          ),
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 20.0),
                              child: Text(
                                'Jivonex'.tr,
                                style: textTheme.displaySmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Quick Preview Button for Active Sessions
                  Positioned(
                    top: MediaQuery.of(context).padding.top + 8,
                    left: 16,
                    child: InkWell(
                      onTap: controller.toggleActiveSessionsPreview,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _kBrandTertiary.withValues(alpha: 0.8),
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.devices_rounded,
                              color: Colors.white,
                              size: 13,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'active_sessions'.tr,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Floating Environment Switcher (styled to match the banner theme)
                  Positioned(
                    top: MediaQuery.of(context).padding.top + 8,
                    right: 16,
                    child: Obx(
                      () => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _kBrandTertiary.withValues(alpha: 0.75),
                            width: 1.2,
                          ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: controller.selectedEnvironment.value,
                            dropdownColor: _kBrandPrimary,
                            icon: const Icon(
                              Icons.arrow_drop_down,
                              color: _kBrandTertiary,
                              size: 18,
                            ),
                            style: textTheme.labelMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                            isDense: true,
                            onChanged: (String? newValue) {
                              if (newValue != null) {
                                controller.changeEnvironment(newValue);
                              }
                            },
                            items: Endpoints.environments.keys
                                .map<DropdownMenuItem<String>>((String value) {
                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(value),
                                  );
                                })
                                .toList(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              // 2. Beautiful Form Fields Container
              Padding(
                padding: const EdgeInsets.fromLTRB(24.0, 10.0, 24.0, 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Smooth form transition
                    Obx(
                      () => AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder:
                            (Widget child, Animation<double> animation) {
                              return FadeTransition(
                                opacity: animation,
                                child: SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0.0, 0.04),
                                    end: Offset.zero,
                                  ).animate(animation),
                                  child: child,
                                ),
                              );
                            },
                        child: controller.isSessionLimitReached.value
                            ? _buildActiveSessionsView(context)
                            : (controller.isLogin.value
                                  ? _buildLoginForm(context)
                                  : _buildRegisterForm(context)),
                      ),
                    ),
                    const SizedBox(height: 32),
                    // // Divider ("Or continue with")
                    // Row(
                    //   children: [
                    //     Expanded(child: Divider(color: colorScheme.outlineVariant.withValues(alpha: 0.5))),
                    //     Padding(
                    //       padding: const EdgeInsets.symmetric(horizontal: 16),
                    //       child: Text(
                    //         'or_continue_with'.tr,
                    //         style: textTheme.labelSmall?.copyWith(
                    //           color: Colors.black38,
                    //           fontWeight: FontWeight.w500,
                    //         ),
                    //       ),
                    //     ),
                    //     Expanded(child: Divider(color: colorScheme.outlineVariant.withValues(alpha: 0.5))),
                    //   ],
                    // ),
                    // const SizedBox(height: 24),
                    //
                    // // Social Buttons (Google/Apple)
                    // Row(
                    //   children: [
                    //     Expanded(
                    //       child: CustomButton(
                    //         text: 'Google',
                    //         onPressed: controller.onGoogleSignIn,
                    //         type: CustomButtonType.outline,
                    //         assetIcon: 'assets/svgs/g_logo.svg',
                    //         height: 52,
                    //         color: const Color(0xFFF1F1FA),
                    //         textColor: Colors.black87,
                    //       ),
                    //     ),
                    //     const SizedBox(width: 16),
                    //     Expanded(
                    //       child: CustomButton(
                    //         text: 'Apple',
                    //         onPressed: controller.onAppleSignUp,
                    //         type: CustomButtonType.outline,
                    //         icon: Icons.apple,
                    //         height: 52,
                    //         color: const Color(0xFFF1F1FA),
                    //         textColor: Colors.black87,
                    //       ),
                    //     ),
                    //   ],
                    // ),
                    // const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveSessionsView(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final isSlotAvailable = controller.isSlotAvailable.value;
    final sessions = controller.activeSessions;
    final maxLimit = controller.maxSessions.value;
    final loggingOutId = controller.loggingOutSessionId.value;
    return KeyedSubtree(
      key: const ValueKey('active_sessions_view'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // 1. Header: Devices Icon + Title + Counter Pill
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: _kBrandSecondary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.devices_other_rounded,
                  color: _kBrandSecondaryDark,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'active_sessions'.tr,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: _kBrandPrimary,
                              fontSize: 18,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3.5,
                          ),
                          decoration: BoxDecoration(
                            color: isSlotAvailable
                                ? _kBrandSecondary.withValues(alpha: 0.12)
                                : _kBrandTertiary.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSlotAvailable
                                  ? _kBrandSecondaryDark.withValues(alpha: 0.3)
                                  : _kBrandTertiary.withValues(alpha: 0.5),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: isSlotAvailable
                                      ? _kBrandSecondaryDark
                                      : const Color(0xFFD97706),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                '${sessions.length} / $maxLimit Active',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: isSlotAvailable
                                      ? _kBrandSecondaryDark
                                      : const Color(0xFF92400E),
                                  fontSize: 10.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'device_limit_reached'.tr,
                      style: textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF64748B),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // 2. Alert / Notice Banner
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isSlotAvailable
                  ? const Color(0xFFF0FDF4)
                  : const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSlotAvailable
                    ? _kBrandSecondary.withValues(alpha: 0.35)
                    : const Color(0xFFFDE68A),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isSlotAvailable
                      ? Icons.check_circle_outline_rounded
                      : Icons.info_outline_rounded,
                  color: isSlotAvailable
                      ? _kBrandSecondaryDark
                      : const Color(0xFFD97706),
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    isSlotAvailable
                        ? 'Session slot freed! You can now proceed to sign in.'
                        : 'Log out of an active session to sign in on this device.',
                    style: TextStyle(
                      color: isSlotAvailable
                          ? _kBrandSecondaryDark
                          : const Color(0xFF92400E),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // 3. List of Active Sessions
          if (sessions.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24),
              alignment: Alignment.center,
              child: Text(
                'no_active_sessions'.tr,
                style: textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF94A3B8),
                ),
              ),
            )
          else
            ListView.separated(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: sessions.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final session = sessions[index];
                final isLoggingOut = loggingOutId == session.id;
                final platformUpper = session.platform.toUpperCase();
                final deviceUpper = session.device.toUpperCase();
                final isMobile =
                    platformUpper.contains('MOBILE') ||
                    deviceUpper.contains('MOBILE') ||
                    deviceUpper.contains('ANDROID') ||
                    deviceUpper.contains('IOS') ||
                    deviceUpper.contains('PHONE');
                String deviceTitle;
                IconData deviceIcon;
                if (isMobile) {
                  if (deviceUpper.contains('ANDROID')) {
                    deviceTitle = 'Android App';
                  } else if (deviceUpper.contains('IOS') ||
                      deviceUpper.contains('IPHONE')) {
                    deviceTitle = 'iPhone App';
                  } else {
                    deviceTitle = 'Mobile Device';
                  }
                  deviceIcon = Icons.phone_android_rounded;
                } else {
                  if (deviceUpper.contains('CHROME')) {
                    deviceTitle = 'Chrome Browser';
                  } else if (deviceUpper.contains('FIREFOX')) {
                    deviceTitle = 'Firefox Browser';
                  } else {
                    deviceTitle = 'Web Browser';
                  }
                  deviceIcon = Icons.laptop_chromebook_rounded;
                }
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFFE2E8F0),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      // Device Icon Squircle
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: _kBrandSecondary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: _kBrandSecondary.withValues(alpha: 0.20),
                            width: 1,
                          ),
                        ),
                        child: Icon(
                          deviceIcon,
                          color: _kBrandSecondaryDark,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Title + Meta
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    deviceTitle,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: _kBrandPrimary,
                                      fontSize: 13,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 1.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE2E8F0),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    '#${index + 1}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 9.5,
                                      color: Color(0xFF475569),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                const Icon(
                                  Icons.access_time_rounded,
                                  size: 11,
                                  color: Color(0xFF94A3B8),
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    session.lastActivityAt.isNotEmpty
                                        ? session.lastActivityAt
                                        : 'Active session',
                                    style: const TextStyle(
                                      color: Color(0xFF64748B),
                                      fontSize: 10.5,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (session.ipAddress.isNotEmpty) ...[
                                  const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    child: Text(
                                      '•',
                                      style: TextStyle(
                                        color: Color(0xFFCBD5E1),
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
                                  Flexible(
                                    child: Text(
                                      session.ipAddress,
                                      style: const TextStyle(
                                        color: Color(0xFF94A3B8),
                                        fontSize: 10.5,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Sleek Logout Pill Button
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: isLoggingOut
                              ? null
                              : () => controller.logoutActiveSession(session),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF2F2),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: const Color(0xFFFECACA),
                                width: 1,
                              ),
                            ),
                            child: isLoggingOut
                                ? const SizedBox(
                                    width: 13,
                                    height: 13,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Color(0xFFDC2626),
                                    ),
                                  )
                                : Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: const [
                                      Icon(
                                        Icons.logout_rounded,
                                        size: 12,
                                        color: Color(0xFFDC2626),
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'Logout',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFFDC2626),
                                          fontSize: 11.5,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          const SizedBox(height: 18),
          // 4. Proceed to Sign In Button (Brand styling with smooth state transitions)
          GestureDetector(
            onTap: isSlotAvailable ? controller.proceedToSignIn : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              height: 52,
              decoration: BoxDecoration(
                gradient: isSlotAvailable
                    ? const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [_kBrandPrimary, _kBrandPrimaryLight],
                      )
                    : null,
                color: isSlotAvailable ? null : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(16),
                border: isSlotAvailable
                    ? null
                    : Border.all(color: const Color(0xFFE2E8F0), width: 1),
                boxShadow: isSlotAvailable
                    ? [
                        BoxShadow(
                          color: _kBrandPrimary.withValues(alpha: 0.35),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ]
                    : null,
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'PROCEED TO SIGN IN',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13.5,
                      letterSpacing: 0.6,
                      color: isSlotAvailable
                          ? Colors.white
                          : const Color(0xFF94A3B8),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: isSlotAvailable
                        ? Colors.white
                        : const Color(0xFF94A3B8),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          // 5. Back to Login Button
          Center(
            child: TextButton.icon(
              onPressed: controller.clearSessionLimit,
              style: TextButton.styleFrom(
                foregroundColor: _kBrandPrimary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.arrow_back_rounded, size: 15),
              label: Text(
                'back_to_sign_in'.tr,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginForm(BuildContext context) {
    final theme = Theme.of(context);
    return KeyedSubtree(
      key: const ValueKey('login_form'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Obx(
            () => _LoginMethodSegmented(
              value: controller.loginMethod.value,
              onChanged: controller.setLoginMethod,
            ),
          ),
          const SizedBox(height: 24),
          // Dynamic Login Fields enclosed in a single unified Card container
          Obx(() {
            if (controller.emailController.text.isNotEmpty &&
                controller.emailController.text.trim().isEmpty) {
              controller.emailController.clear();
            }
            final textStyle = theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            );
            final hintStyle = theme.textTheme.bodyLarge?.copyWith(
              color: Colors.black38,
              fontWeight: FontWeight.w400,
            );
            switch (controller.loginMethod.value) {
              case 'email':
                return Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                    border: Border.all(
                      color: const Color(0xFFE5E7F0),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    children: [
                      TextField(
                        key: const ValueKey('email_field'),
                        scrollPadding: const EdgeInsets.only(bottom: 180),
                        focusNode: controller.emailFocusNode,
                        controller: controller.emailController,
                        cursorColor: _kBrandPrimary,
                        keyboardType: TextInputType.emailAddress,
                        inputFormatters: [
                          FilteringTextInputFormatter.deny(RegExp(r'\s')),
                        ],
                        textInputAction: TextInputAction.next,
                        onTap: () =>
                            controller.openRememberedLoginPicker(context),
                        onSubmitted: (_) =>
                            controller.passwordFocusNode.requestFocus(),
                        style: textStyle,
                        decoration: InputDecoration(
                          filled: false,
                          hintText: 'email'.tr.isNotEmpty
                              ? 'email'.tr
                              : 'Email',
                          hintStyle: hintStyle,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 18,
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          suffixIcon: const Icon(
                            Icons.email_outlined,
                            color: Colors.black26,
                          ),
                        ),
                      ),
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: Color(0xFFE5E7F0),
                      ),
                      TextField(
                        controller: controller.passwordController,
                        scrollPadding: const EdgeInsets.only(bottom: 130),
                        focusNode: controller.passwordFocusNode,
                        obscureText: !controller.isPasswordVisible.value,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => controller.onAuthAction(),
                        style: textStyle,
                        decoration: InputDecoration(
                          filled: false,
                          hintText: 'password'.tr,
                          hintStyle: hintStyle,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 18,
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          suffixIcon: IconButton(
                            icon: Icon(
                              controller.isPasswordVisible.value
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: Colors.black26,
                            ),
                            onPressed: controller.togglePasswordVisibility,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              case 'phone':
                return Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                    border: Border.all(
                      color: const Color(0xFFE5E7F0),
                      width: 1.5,
                    ),
                  ),
                  child: TextField(
                    key: const ValueKey('phone_field'),
                    scrollPadding: const EdgeInsets.only(bottom: 130),
                    focusNode: controller.phoneFocusNode,
                    controller: controller.phoneController,
                    keyboardType: TextInputType.phone,
                    onTap: () => controller.openRememberedLoginPicker(context),
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(10),
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => controller.onAuthAction(),
                    style: textStyle,
                    decoration: InputDecoration(
                      filled: false,
                      hintText: 'phone_number'.tr,
                      hintStyle: hintStyle,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 18,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      suffixIcon: const Icon(
                        Icons.phone_android_outlined,
                        color: Colors.black26,
                      ),
                    ),
                  ),
                );
              case 'mpin':
                return Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                    border: Border.all(
                      color: const Color(0xFFE5E7F0),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    children: [
                      if (!controller.unlockMode.value) ...[
                        TextField(
                          key: const ValueKey('phone_field'),
                          scrollPadding: const EdgeInsets.only(bottom: 180),
                          focusNode: controller.phoneFocusNode,
                          controller: controller.phoneController,
                          keyboardType: TextInputType.text,
                          onTap: () =>
                              controller.openRememberedLoginPicker(context),
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(10),
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          textInputAction: TextInputAction.next,
                          onSubmitted: (_) =>
                              controller.mpinFocusNode.requestFocus(),
                          style: textStyle,
                          decoration: InputDecoration(
                            filled: false,
                            hintText: 'username_email_phone'.tr,
                            hintStyle: hintStyle,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 18,
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            suffixIcon: const Icon(
                              Icons.phone_android_outlined,
                              color: Colors.black26,
                            ),
                          ),
                        ),
                        const Divider(
                          height: 1,
                          thickness: 1,
                          color: Color(0xFFE5E7F0),
                        ),
                      ],
                      TextField(
                        key: const ValueKey('mpin_field'),
                        scrollPadding: const EdgeInsets.only(bottom: 130),
                        focusNode: controller.mpinFocusNode,
                        controller: controller.mpinController,
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(4),
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        textAlign: TextAlign.left,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => controller.onAuthAction(),
                        style: textStyle,
                        decoration: InputDecoration(
                          filled: false,
                          hintText: controller.unlockMode.value
                              ? 'unlock_with_mpin'.tr
                              : 'enter_mpin'.tr,
                          hintStyle: hintStyle,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 18,
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          suffixIcon: const Icon(
                            Icons.lock_outline,
                            color: Colors.black26,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              default:
                return const SizedBox.shrink();
            }
          }),
          const SizedBox(height: 16),
          // Forgot Password & Remember Me
          Obx(() {
            final method = controller.loginMethod.value;
            final canRemember = method == 'email';
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (canRemember)
                  Row(
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: Checkbox(
                          value: controller.isRememberMe.value,
                          onChanged: controller.toggleRememberMe,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                          activeColor:
                              _kBrandTertiary, // Warm Brand Amber (#FBAE52)
                          checkColor: _kBrandPrimary,
                          side: BorderSide(
                            color: controller.isRememberMe.value
                                ? _kBrandTertiary
                                : Colors.black26,
                            width: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'remember_me'.tr,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  )
                else
                  const SizedBox.shrink(),
                TextButton(
                  onPressed: () {
                    if (method == 'mpin') {
                      Get.toNamed(AppRoutes.forgetMpin);
                    } else {
                      Get.toNamed(AppRoutes.forgetPassword);
                    }
                  },
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    method == 'mpin'
                        ? 'forgot_mpin_title'.tr
                        : 'forgot_password'.tr,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: _kBrandTertiary, // Warm Brand Amber (#FBAE52)
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            );
          }),
          const SizedBox(height: 24),
          // Brand Navy Gradient CTA Login Button
          Obx(() {
            final method = controller.loginMethod.value;
            final label = method == 'phone'
                ? 'send_otp'.tr
                : (method == 'mpin' ? 'unlock'.tr : 'login'.tr);
            return GestureDetector(
              onTap: controller.isLoading.value
                  ? null
                  : controller.onAuthAction,
              child: Container(
                height: 56,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      _kBrandPrimary, // Deep Brand Navy (#10243C)
                      _kBrandPrimaryLight, // Elevated Brand Navy (#1B3D63)
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: _kBrandPrimary.withValues(
                        alpha: 0.35,
                      ), // Brand Navy drop shadow
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: controller.isLoading.value
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : Text(
                        label,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildRegisterForm(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final textStyle = theme.textTheme.bodyLarge?.copyWith(
      fontWeight: FontWeight.w500,
      color: Colors.black87,
    );
    final hintStyle = theme.textTheme.bodyLarge?.copyWith(
      color: Colors.black26,
      fontWeight: FontWeight.w400,
    );
    return KeyedSubtree(
      key: const ValueKey('register_form'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
              border: Border.all(color: const Color(0xFFE5E7F0), width: 1.5),
            ),
            child: Column(
              children: [
                TextField(
                  controller: controller.usernameController,
                  focusNode: controller.usernameFocusNode,
                  keyboardType: TextInputType.name,
                  textInputAction: TextInputAction.next,
                  onSubmitted: (_) => controller.selectDate(context),
                  style: textStyle,
                  decoration: InputDecoration(
                    filled: false,
                    hintText: 'username'.tr,
                    hintStyle: hintStyle,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 18,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    suffixIcon: const Icon(
                      Icons.person_outline,
                      color: Colors.black26,
                    ),
                  ),
                ),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFE5E7F0),
                ),
                GestureDetector(
                  onTap: () => controller.selectDate(context),
                  child: AbsorbPointer(
                    child: TextField(
                      controller: controller.dobController,
                      style: textStyle,
                      decoration: InputDecoration(
                        filled: false,
                        hintText: 'dob'.tr,
                        hintStyle: hintStyle,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 18,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        suffixIcon: const Icon(
                          Icons.calendar_today_outlined,
                          color: Colors.black26,
                        ),
                      ),
                    ),
                  ),
                ),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFE5E7F0),
                ),
                TextField(
                  controller: controller.phoneController,
                  focusNode: controller.phoneFocusNode,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  onSubmitted: (_) => controller.emailFocusNode.requestFocus(),
                  style: textStyle,
                  decoration: InputDecoration(
                    filled: false,
                    hintText: 'phone_number'.tr,
                    hintStyle: hintStyle,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 18,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    suffixIcon: const Icon(
                      Icons.phone_android_outlined,
                      color: Colors.black26,
                    ),
                  ),
                ),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFE5E7F0),
                ),
                TextField(
                  controller: controller.emailController,
                  focusNode: controller.emailFocusNode,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  onSubmitted: (_) =>
                      controller.passwordFocusNode.requestFocus(),
                  style: textStyle,
                  decoration: InputDecoration(
                    filled: false,
                    hintText: 'email'.tr,
                    hintStyle: hintStyle,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 18,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    suffixIcon: const Icon(
                      Icons.email_outlined,
                      color: Colors.black26,
                    ),
                  ),
                ),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFE5E7F0),
                ),
                TextField(
                  controller: controller.passwordController,
                  focusNode: controller.passwordFocusNode,
                  obscureText: !controller.isPasswordVisible.value,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => controller.onAuthAction(),
                  style: textStyle,
                  decoration: InputDecoration(
                    filled: false,
                    hintText: 'password'.tr,
                    hintStyle: hintStyle,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 18,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    suffixIcon: IconButton(
                      icon: Icon(
                        controller.isPasswordVisible.value
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: Colors.black26,
                      ),
                      onPressed: controller.togglePasswordVisibility,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Terms style alignment
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              text: 'by_signing_up_agree'.tr,
              style: textTheme.bodySmall?.copyWith(
                color: Colors.black54,
                height: 1.5,
              ),
              children: [
                TextSpan(
                  text: 'terms_service'.tr,
                  style: textTheme.bodySmall?.copyWith(
                    color: _kBrandSecondaryDark,
                    fontWeight: FontWeight.bold,
                  ),
                  recognizer: TapGestureRecognizer()
                    ..onTap = () {
                      // TODO: Navigate to Terms
                    },
                ),
                TextSpan(
                  text: 'and'.tr,
                  style: textTheme.bodySmall?.copyWith(color: Colors.black54),
                ),
                TextSpan(
                  text: 'privacy_policy'.tr,
                  style: textTheme.bodySmall?.copyWith(
                    color: _kBrandSecondaryDark,
                    fontWeight: FontWeight.bold,
                  ),
                  recognizer: TapGestureRecognizer()
                    ..onTap = () {
                      // TODO: Navigate to Privacy Policy
                    },
                ),
                TextSpan(
                  text: 'including'.tr,
                  style: textTheme.bodySmall?.copyWith(color: Colors.black54),
                ),
                TextSpan(
                  text: 'cookie_use'.tr,
                  style: textTheme.bodySmall?.copyWith(
                    color: _kBrandSecondaryDark,
                    fontWeight: FontWeight.bold,
                  ),
                  recognizer: TapGestureRecognizer()
                    ..onTap = () {
                      // TODO: Navigate to Cookie Use
                    },
                ),
                TextSpan(
                  text: 'period'.tr,
                  style: textTheme.bodySmall?.copyWith(color: Colors.black54),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: controller.onAuthAction,
            child: Container(
              height: 56,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    _kBrandPrimary, // Deep Brand Navy (#10243C)
                    _kBrandPrimaryLight, // Elevated Brand Navy (#1B3D63)
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: _kBrandPrimary.withValues(
                      alpha: 0.35,
                    ), // Brand Navy drop shadow
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                'sign_up'.tr,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginMethodSegmented extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  const _LoginMethodSegmented({required this.value, required this.onChanged});
  @override
  Widget build(BuildContext context) {
    int index = 0;
    if (value == 'phone') index = 1;
    if (value == 'mpin') index = 2;
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final segmentW = w / 3;
        return Container(
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFFF1F1FA),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                left: segmentW * index,
                top: 0,
                bottom: 0,
                width: segmentW,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Container(
                    decoration: BoxDecoration(
                      color: _kBrandSecondary, // Secondary Brand Teal (#18B7BB)
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: _kBrandSecondary.withValues(alpha: 0.28),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  _SegmentItem(
                    label: 'email'.tr,
                    icon: Icons.email_outlined,
                    selected: index == 0,
                    onTap: () => onChanged('email'),
                  ),
                  _SegmentItem(
                    label: 'phone'.tr,
                    icon: Icons.phone_outlined,
                    selected: index == 1,
                    onTap: () => onChanged('phone'),
                  ),
                  _SegmentItem(
                    label: 'mpin'.tr,
                    icon: Icons.lock_outline,
                    selected: index == 2,
                    onTap: () => onChanged('mpin'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SegmentItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _SegmentItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? _kBrandPrimary : Colors.black45,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: selected ? _kBrandPrimary : Colors.black45,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthBackground extends StatelessWidget {
  const _AuthBackground();
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Positioned.fill(
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  scheme.surface,
                  scheme.surfaceContainerHighest.withValues(alpha: 0.55),
                  scheme.surface,
                ],
                stops: const [0, 0.55, 1],
              ),
            ),
          ),
          Positioned(
            top: -90,
            left: -60,
            child: _GlowBlob(color: _kBrandPrimary.withValues(alpha: 0.16)),
          ),
          Positioned(
            bottom: -120,
            right: -70,
            child: _GlowBlob(color: _kBrandTertiary.withValues(alpha: 0.14)),
          ),
          Positioned(
            top: 180,
            right: -80,
            child: _GlowBlob(color: _kBrandSecondary.withValues(alpha: 0.12)),
          ),
        ],
      ),
    );
  }
}

class _GlowBlob extends StatelessWidget {
  final Color color;
  const _GlowBlob({required this.color});
  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Container(
          width: 220,
          height: 220,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      ),
    );
  }
}

class HeaderCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height * 0.70); // Starts high on the left side
    // Smooth cubic wave dipping in the middle-left and sweeping up towards the right
    path.cubicTo(
      size.width * 0.30,
      size.height * 0.98, // First control point (dip depth)
      size.width * 0.75,
      size.height * 0.65, // Second control point
      size.width,
      size.height * 0.82, // Ends on the right side
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class HeaderIllustrationsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.20)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final fillPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..style = PaintingStyle.fill;
    // --- DRAW LAMP 1 (Left) ---
    double lamp1X = size.width * 0.18;
    double lamp1Y = size.height * 0.36;
    // Cord
    canvas.drawLine(Offset(lamp1X, 0), Offset(lamp1X, lamp1Y), linePaint);
    // Shade (Dome)
    Path shadePath1 = Path();
    shadePath1.moveTo(lamp1X - 22, lamp1Y + 10);
    shadePath1.quadraticBezierTo(lamp1X - 22, lamp1Y - 12, lamp1X, lamp1Y - 12);
    shadePath1.quadraticBezierTo(
      lamp1X + 22,
      lamp1Y - 12,
      lamp1X + 22,
      lamp1Y + 10,
    );
    shadePath1.quadraticBezierTo(lamp1X, lamp1Y + 13, lamp1X - 22, lamp1Y + 10);
    shadePath1.close();
    canvas.drawPath(shadePath1, fillPaint);
    // Bulb glow & warm amber bulb core (#FBAE52)
    final glowPaint = Paint()
      ..color = _kBrandTertiary.withValues(alpha: 0.42)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    final bulbCorePaint = Paint()
      ..color = _kBrandTertiary.withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(lamp1X, lamp1Y + 12), 16, glowPaint);
    canvas.drawCircle(Offset(lamp1X, lamp1Y + 10), 4.5, bulbCorePaint);
    // --- DRAW LAMP 2 (Middle) ---
    double lamp2X = size.width * 0.48;
    double lamp2Y = size.height * 0.26;
    // Cord
    canvas.drawLine(Offset(lamp2X, 0), Offset(lamp2X, lamp2Y), linePaint);
    // Shade
    Path shadePath2 = Path();
    shadePath2.moveTo(lamp2X - 18, lamp2Y + 8);
    shadePath2.quadraticBezierTo(lamp2X - 18, lamp2Y - 10, lamp2X, lamp2Y - 10);
    shadePath2.quadraticBezierTo(
      lamp2X + 18,
      lamp2Y - 10,
      lamp2X + 18,
      lamp2Y + 8,
    );
    shadePath2.quadraticBezierTo(lamp2X, lamp2Y + 10, lamp2X - 18, lamp2Y + 8);
    shadePath2.close();
    canvas.drawPath(shadePath2, fillPaint);
    canvas.drawCircle(Offset(lamp2X, lamp2Y + 10), 12, glowPaint);
    canvas.drawCircle(Offset(lamp2X, lamp2Y + 8), 3.8, bulbCorePaint);
    // --- DRAW CLOCK (Right — spaced cleanly below the Dev badge) ---
    double clockX = size.width * 0.80;
    double clockY = size.height * 0.34;
    double clockRadius = 20;
    canvas.drawCircle(Offset(clockX, clockY), clockRadius, fillPaint);
    // Clock Center Dot (#FBAE52 Warm Amber)
    final dotPaint = Paint()
      ..color = _kBrandTertiary.withValues(alpha: 0.90)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(clockX, clockY), 2.2, dotPaint);
    // Clock Hands
    final handPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final hourHandPaint = Paint()
      ..color = _kBrandTertiary.withValues(alpha: 0.80)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    // Minute Hand
    canvas.drawLine(
      Offset(clockX, clockY),
      Offset(clockX - 2, clockY - clockRadius + 6),
      handPaint,
    );
    // Hour Hand (points to 4 in Warm Amber #FBAE52)
    canvas.drawLine(
      Offset(clockX, clockY),
      Offset(clockX + 8, clockY + 5),
      hourHandPaint,
    );
    // --- DRAW PLANT AND POT (Spaced right & lower to clear 'Jivonex' text, in #FBAE52 Warm Amber) ---
    double potX = size.width * 0.80;
    double potY = size.height * 0.67;
    final leafPaint = Paint()
      ..color = _kBrandTertiary.withValues(alpha: 0.28)
      ..style = PaintingStyle.fill;
    final centerLeafPaint = Paint()
      ..color = _kBrandTertiary.withValues(alpha: 0.42)
      ..style = PaintingStyle.fill;
    final potPaint = Paint()
      ..color = _kBrandTertiary.withValues(alpha: 0.65)
      ..style = PaintingStyle.fill;
    // Left leaf
    canvas.save();
    canvas.translate(potX - 10, potY - 12);
    canvas.rotate(-0.35);
    canvas.drawOval(const Rect.fromLTWH(-6, -22, 12, 30), leafPaint);
    canvas.restore();
    // Right leaf
    canvas.save();
    canvas.translate(potX + 10, potY - 15);
    canvas.rotate(0.25);
    canvas.drawOval(const Rect.fromLTWH(-8, -28, 16, 36), leafPaint);
    canvas.restore();
    // Center tall leaf
    canvas.save();
    canvas.translate(potX, potY - 18);
    canvas.drawOval(const Rect.fromLTWH(-8, -30, 16, 38), centerLeafPaint);
    canvas.restore();
    // Potted container
    Path potPath = Path();
    potPath.moveTo(potX - 18, potY);
    potPath.quadraticBezierTo(potX - 18, potY + 12, potX, potY + 14);
    potPath.quadraticBezierTo(potX + 18, potY + 12, potX + 18, potY);
    potPath.close();
    canvas.drawPath(potPath, potPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
