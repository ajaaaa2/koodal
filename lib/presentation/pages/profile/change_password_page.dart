import 'package:flutter/material.dart';
import 'package:flutter_application_1/presentation/pages/profile/widgets/settings_widgets.dart';
import 'package:flutter_application_1/core/widgets/gradient_button.dart';
import 'package:flutter_application_1/core/utils/constants.dart';
// --- 1. IMPORT THE NEW WIDGET ---
import 'package:flutter_application_1/core/widgets/modern_text_field.dart';

class ChangePasswordPage extends StatefulWidget {
  // ... (StatefulWidget is unchanged)
  const ChangePasswordPage({Key? key}) : super(key: key);

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  // ... (State variables and methods are unchanged)
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscureOld = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submitChangePassword() {
    // ... (Method is unchanged)
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Password changed successfully! (Mock)'),
        backgroundColor: AppConstants.tealGradient[0],
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // ... (AppBar is unchanged)
        title: const Text(
          'Change Password',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.largePadding),
        child: Column(
          children: [
            // --- 2. USE THE NEW WIDGET ---
            const SectionHeader(title: 'Current Password'),
            ModernTextField(
              controller: _oldPasswordController,
              hintText: 'Enter your old password',
              obscureText: _obscureOld,
              icon: Icons.lock_outline,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureOld
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.grey.shade600,
                ),
                onPressed: () => setState(() => _obscureOld = !_obscureOld),
              ),
            ),
            const SizedBox(height: AppConstants.largePadding),
            const SectionHeader(title: 'New Password'),
            ModernTextField(
              controller: _newPasswordController,
              hintText: 'Enter your new password',
              obscureText: _obscureNew,
              icon: Icons.lock_outline,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureNew
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.grey.shade600,
                ),
                onPressed: () => setState(() => _obscureNew = !_obscureNew),
              ),
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            ModernTextField(
              controller: _confirmPasswordController,
              hintText: 'Confirm new password',
              obscureText: _obscureConfirm,
              icon: Icons.lock_outline,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirm
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.grey.shade600,
                ),
                onPressed: () =>
                    setState(() => _obscureConfirm = !_obscureConfirm),
              ),
            ),
            const SizedBox(height: 40),

            // Save Button
            GradientButton(
              onPressed: _submitChangePassword,
              gradientColors: AppConstants.purpleGradient,
              child: const Text('Save Password'),
            ),
          ],
        ),
      ),
    );
  }
}

// --- 3. DELETE THE _PasswordTextField WIDGET ---