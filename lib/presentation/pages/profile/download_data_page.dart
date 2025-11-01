import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/widgets/gradient_button.dart';
import 'package:flutter_application_1/core/utils/constants.dart';

class DownloadDataPage extends StatelessWidget {
  const DownloadDataPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // ... (AppBar is unchanged)
        title: const Text(
          'Download Your Data',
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
                gradient: const LinearGradient(
                  colors: AppConstants.purpleGradient,
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.download_outlined, size: 60, color: Colors.white),
            ),
            const SizedBox(height: AppConstants.largePadding),
            const Text(
              // ... (Text is unchanged)
              'Get a Copy of Your Data',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              // ... (Text is unchanged)
              'We\'ll email you a link to a file containing your account information, posts, and activity. This may take up to 48 hours.',
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey.shade400,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const Spacer(),
            GradientButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  // --- FIX: Removed const ---
                  SnackBar(
                    content: const Text('Request received. We\'ll email you.'),
                    backgroundColor: AppConstants.tealGradient[0],
                  ),
                );
                Navigator.pop(context);
              },
              gradientColors: AppConstants.purpleGradient,
              child: const Text('Request Download'),
            ),
          ],
        ),
      ),
    );
  }
}