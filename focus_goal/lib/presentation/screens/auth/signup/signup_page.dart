//signup_page.dart
import 'package:flutter/material.dart';
import '../../../../core/extensions/context_extensions.dart';

import 'signup_form.dart'; // We'll create this file soon

class SignupPage extends StatelessWidget {
  const SignupPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          'FG',
          style: text.titleLarge?.copyWith(
            color: colors.onPrimary,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.6,
          ),
        ),
        centerTitle: false,
        elevation: 0,
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),

          child: FractionallySizedBox(
            widthFactor: 0.75,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Card(
                color: colors.surface,
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),

                child: const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: SignupForm(), // custom form widget we'll make next
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
