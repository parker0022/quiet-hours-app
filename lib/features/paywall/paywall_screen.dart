import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quiet_hours/core/theme/app_colors.dart';
import 'package:quiet_hours/core/theme/app_text_styles.dart';
import 'package:quiet_hours/core/widgets/primary_button.dart';

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  @override
  State<PaywallScreen> createState() =>
      _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {

  String _selectedPlan = 'annual';

  Future<void> _onPurchase() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Purchase coming soon!'),
      ),
    );
  }

  Future<void> _restorePurchases() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('No previous purchase found.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [

            // Top bar
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              child: Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [

                  // Close button
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(
                      Icons.close,
                      color: Color(0xFF888888),
                      size: 24,
                    ),
                  ),

                  // Restore button
                  TextButton(
                    onPressed: _restorePurchases,
                    child: const Text(
                      'Restore',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),

                ],
              ),
            ),

            // Scrollable content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                ),
                child: Column(
                  children: [

                    const SizedBox(height: 16),

                    // Hero illustration
                    const CircleAvatar(
                      radius: 60,
                      backgroundColor: AppColors.bgDark,
                      child: Icon(
                        Icons.shield_outlined,
                        color: Colors.white,
                        size: 48,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Headline
                    const Text(
                      'Quiet Hours Pro',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 8),

                    // Subheadline
                    const Text(
                      'Everything you need to make focus a habit.',
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xFF555555),
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 32),

                    // Feature list
                    const _FeatureRow(
                      text: 'Unlimited history and stats',
                    ),
                    const SizedBox(height: 12),
                    const _FeatureRow(
                      text: 'Custom session lengths',
                    ),
                    const SizedBox(height: 12),
                    const _FeatureRow(
                      text: 'Block any app you choose',
                    ),
                    const SizedBox(height: 12),
                    const _FeatureRow(
                      text: 'Home screen widget and Apple Watch',
                    ),
                    const SizedBox(height: 12),
                    const _FeatureRow(
                      text: 'Deep work mode (no early exit)',
                    ),

                    const SizedBox(height: 32),

                    // Plan selector
                    Row(
                      children: [

                        // Monthly plan
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedPlan = 'monthly';
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                borderRadius:
                                    BorderRadius.circular(16),
                                border: Border.all(
                                  color: _selectedPlan ==
                                          'monthly'
                                      ? AppColors.accent
                                      : const Color(0xFFDDDDDD),
                                  width: _selectedPlan ==
                                          'monthly'
                                      ? 2
                                      : 1,
                                ),
                              ),
                              child: const Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Monthly',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight:
                                          FontWeight.w600,
                                      color:
                                          AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    '\$2.99/month',
                                    style: TextStyle(
                                      fontSize: 15,
                                      color:
                                          AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Cancel anytime',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color:
                                          AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        // Annual plan
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedPlan = 'annual';
                              });
                            },
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [

                                Container(
                                  padding:
                                      const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    borderRadius:
                                        BorderRadius.circular(
                                      16,
                                    ),
                                    border: Border.all(
                                      color: _selectedPlan ==
                                              'annual'
                                          ? AppColors.accent
                                          : const Color(
                                              0xFFDDDDDD,
                                            ),
                                      width: _selectedPlan ==
                                              'annual'
                                          ? 2
                                          : 1,
                                    ),
                                  ),
                                  child: const Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Annual',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight:
                                              FontWeight.w600,
                                          color: AppColors
                                              .textPrimary,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        '\$19/year',
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: AppColors
                                              .textPrimary,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        'Save 47%',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AppColors
                                              .textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Best value badge
                                Positioned(
                                  top: -10,
                                  right: 8,
                                  child: Container(
                                    padding:
                                        const EdgeInsets
                                            .symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.accent,
                                      borderRadius:
                                          BorderRadius.circular(
                                        100,
                                      ),
                                    ),
                                    child: const Text(
                                      'BEST VALUE',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.white,
                                        fontWeight:
                                            FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),

                              ],
                            ),
                          ),
                        ),

                      ],
                    ),

                    const SizedBox(height: 24),

                    // Primary button
                    PrimaryButton(
                      label: _selectedPlan == 'annual'
                          ? 'Start 7-day free trial'
                          : 'Subscribe',
                      onPressed: _onPurchase,
                    ),

                    const SizedBox(height: 8),

                    // Small print
                    Text(
                      _selectedPlan == 'annual'
                          ? 'Then \$19/year. Cancel anytime in Settings.'
                          : 'Then \$2.99/month. Cancel anytime in Settings.',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF888888),
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 24),

                    // Footer
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: [
                        TextButton(
                          onPressed: () {},
                          child: const Text(
                            'Terms',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF888888),
                            ),
                          ),
                        ),
                        const Text(
                          '·',
                          style: TextStyle(
                            color: Color(0xFF888888),
                          ),
                        ),
                        TextButton(
                          onPressed: () {},
                          child: const Text(
                            'Privacy',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF888888),
                            ),
                          ),
                        ),
                        const Text(
                          '·',
                          style: TextStyle(
                            color: Color(0xFF888888),
                          ),
                        ),
                        TextButton(
                          onPressed: _restorePurchases,
                          child: const Text(
                            'Restore',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF888888),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                  ],
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }
}

// Feature row widget
class _FeatureRow extends StatelessWidget {
  final String text;

  const _FeatureRow({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.check_circle,
          color: AppColors.success,
          size: 20,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}