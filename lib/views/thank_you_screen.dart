import 'package:flutter/material.dart';
import '../core/routes.dart';
import '../services/vote_service.dart';
import '../core/constants/app_colors.dart';
import '../widgets/custom_button.dart';

class ThankYouScreen extends StatelessWidget {
  const ThankYouScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFECFDF5), Color(0xFFD1FAE5)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_circle,
                      color: AppColors.success,
                      size: 80,
                    ),
                  ),
                  const SizedBox(height: 32),

                  const Text(
                    'Vote Submitted Successfully!',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),

                  Text(
                    'Thank you for exercising your democratic right.',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[700],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),

                  Text(
                    'Your vote has been securely recorded and counted.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 48),

                  CustomButton(
                    text: 'View Parties',
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    color: AppColors.primary,
                    icon: Icons.how_to_vote,
                  ),
                  const SizedBox(height: 16),

                  CustomButton(
                    text: 'View Results',
                    onPressed: () {
                      VoteService.commitSessionVotes();
                      Navigator.pushReplacementNamed(context, Routes.results);
                    },
                    color: AppColors.secondary,
                    icon: Icons.bar_chart,
                    isOutlined: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}