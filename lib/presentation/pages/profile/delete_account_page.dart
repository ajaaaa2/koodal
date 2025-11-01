import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/widgets/gradient_button.dart';
import 'package:flutter_application_1/core/utils/constants.dart';
// --- 1. IMPORT THE NEW WIDGET ---
import 'package:flutter_application_1/core/widgets/modern_text_field.dart';

class DeleteAccountPage extends StatefulWidget {
  // ... (StatefulWidget is unchanged)
  const DeleteAccountPage({Key? key}) : super(key: key);

  @override
  State<DeleteAccountPage> createState() => _DeleteAccountPageState();
}

class _DeleteAccountPageState extends State<DeleteAccountPage> {
  // ... (State variables and methods are unchanged)
  final _confirmController = TextEditingController();
  bool _canDelete = false;
  final String _confirmText = 'DELETE';

  @override
  void initState() {
    super.initState();
    _confirmController.addListener(() {
      setState(() {
        _canDelete = _confirmController.text == _confirmText;
      });
    });
  }

  @override
  void dispose() {
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // ... (AppBar is unchanged)
        title: const Text(
          'Delete Account',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.largePadding),
        child: Column(
          children: [
            Container(
              // ... (Icon container is unchanged)
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: AppConstants.pinkGradient[1], // Color(0xFFFF6B6B)
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.warning_amber_rounded, size: 60, color: Colors.white),
            ),
            const SizedBox(height: AppConstants.largePadding),
            const Text(
              // ... (Text is unchanged)
              'Are you sure?',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              // ... (Text is unchanged)
              'This action is irreversible. All your data, posts, messages, and connections will be permanently deleted.',
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey.shade400,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppConstants.largePadding),
            Text(
              // ... (Text is unchanged)
              'To confirm, please type "$_confirmText" in the box below.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade300,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            
            // --- 2. USE THE NEW WIDGET ---
            ModernTextField(
              controller: _confirmController,
              hintText: _confirmText,
              textAlign: TextAlign.center,
            ),
            
            const Spacer(),
            GradientButton(
              // ... (Button is unchanged)
              onPressed: _canDelete
                  ? () {
                      print('Account Deleted');
                    }
                  : null,
              gradientColors: AppConstants.pinkGradient, 
              child: const Text('Permanently Delete Account'),
            ),
          ],
        ),
      ),
    );
  }
}