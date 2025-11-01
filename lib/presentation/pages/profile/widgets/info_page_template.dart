// lib/presentation/pages/profile/widgets/info_page_template.dart
import 'package:flutter/material.dart';

class InfoPageTemplate extends StatelessWidget {
  final String title;
  final String content;

  const InfoPageTemplate({
    Key? key,
    required this.title,
    required this.content,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Text(
          content,
          style: TextStyle(
            fontSize: 15,
            color: Colors.grey.shade300,
            height: 1.6,
          ),
        ),
      ),
    );
  }
}