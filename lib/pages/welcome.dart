import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class Welcome extends StatefulWidget {
  const Welcome({super.key});

  @override
  State<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Center(
          child: Text(
            'FitTrack',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 32),
            const Text(
              'Track Your Progress',
              style: TextStyle(
                fontSize: 32,
                fontStyle: FontStyle.italic,
              ),
            ),
            const Text(
              'Transform Your Fitness Journey',
              style: TextStyle(
                fontSize: 30,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () {
                context.push('/register');
              },
              child: const Text('Get Started'),
            ),
          ],
        ),
      ),
    );
  }
}