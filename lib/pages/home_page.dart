/// Home Page / Onboarding Screen
/// 
/// Initial landing page with 3-step onboarding flow:
/// 1. Welcome screen: JETSET logo + "Travel Reimagined" + description
/// 2. Features screen: 4 feature cards (AI Planning, Collaborate, Global Reach, Memories)
/// 3. Login screen: Google/Apple sign-in options + "Start Your Journey" button
/// 
/// After onboarding, navigates to DashboardPage.
/// 
/// Features:
/// - Smooth page transitions
/// - Responsive design
/// - Platform-specific styling

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../utils/platform_utils.dart';
import 'dashboard_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentStep = 0; // 0, 1, 2

  void _nextStep() {
    if (_currentStep < 2) {
      setState(() => _currentStep++);
    }
  }

  void _goToDashboard() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const DashboardPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && PlatformUtils.isAndroid) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: NetworkImage(
                'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=1920&fit=crop&q=80',
              ),
              fit: BoxFit.cover,
            ),
          ),
          child: SafeArea(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              child: _buildCurrentStep(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _Step1Welcome(key: const ValueKey(0), onNext: _nextStep);
      case 1:
        return _Step2Features(key: const ValueKey(1), onNext: _nextStep);
      case 2:
        return _Step3Login(key: const ValueKey(2), onStart: _goToDashboard);
      default:
        return _Step1Welcome(key: const ValueKey(0), onNext: _nextStep);
    }
  }
}

// ==================== STEP 1: Welcome ====================
class _Step1Welcome extends StatelessWidget {
  final VoidCallback onNext;

  const _Step1Welcome({super.key, required this.onNext});

  @override
  Widget build(BuildContext context) {
    final isDesktop = PlatformUtils.isDesktopSize(context);
    final isTablet = PlatformUtils.isTabletSize(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 60),
          _buildLogo(),
          const Spacer(),
          _buildHeroText(isDesktop: isDesktop, isTablet: isTablet),
          const SizedBox(height: 24),
          _buildSubtitle(isDesktop: isDesktop),
          const Spacer(),
          _buildNextButton(onNext, isDesktop),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildLogo() {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFA855F7), Color(0xFF60A5FA)],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.35),
            width: 2,
          ),
        ),
        child: Text(
          'JETSET',
          style: GoogleFonts.poppins(
            fontSize: 26,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: 2.5,
          ),
        ),
      ),
    );
  }

  Widget _buildHeroText({required bool isDesktop, required bool isTablet}) {
    final double fontSize = isDesktop ? 80 : isTablet ? 72 : 56;
    return Text(
      'Travel\nReimagined',
      textAlign: TextAlign.center,
      style: GoogleFonts.inter(
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        color: Colors.white,
        height: 1.1,
        letterSpacing: -1.2,
        shadows: [
          Shadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );
  }

  Widget _buildSubtitle({required bool isDesktop}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 42 : 30,
            vertical: 28,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.25),
              width: 1.2,
            ),
          ),
          child: Text(
            'Experience the future of travel planning with AI-powered insights, collaborative tools, and seamless journey management.',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: isDesktop ? 20 : 17,
              color: Colors.white,
              height: 1.6,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNextButton(VoidCallback onNext, bool isDesktop) {
    return SizedBox(
      width: isDesktop ? 300 : double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: onNext,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AppTheme.primaryPurple,
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Next',
              style: GoogleFonts.inter(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward, size: 20),
          ],
        ),
      ),
    );
  }
}

// ==================== STEP 2: Features ====================
class _Step2Features extends StatelessWidget {
  final VoidCallback onNext;

  const _Step2Features({super.key, required this.onNext});

  @override
  Widget build(BuildContext context) {
    final isDesktop = PlatformUtils.isDesktopSize(context);
    final isTablet = PlatformUtils.isTabletSize(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 32),
          Text(
            'Everything you need\nfor your journey',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: isDesktop ? 40 : 32,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.2,
              shadows: [
                Shadow(
                  color: Colors.black.withValues(alpha: 0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          _buildFeatureGrid(isDesktop: isDesktop, isTablet: isTablet),
          const Spacer(),
          _buildNextButton(onNext, isDesktop),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildFeatureGrid({required bool isDesktop, required bool isTablet}) {
    final double aspectRatio = isDesktop ? 1.0 : (isTablet ? 0.95 : 0.85);

    return GridView.count(
      crossAxisCount: isDesktop ? 4 : 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: isDesktop ? 24 : 12,
      mainAxisSpacing: isDesktop ? 24 : 12,
      childAspectRatio: aspectRatio,
      children: [
        _buildFeatureCard(
          icon: Icons.bolt,
          title: 'AI Planning',
          description: 'Smart itineraries powered by AI',
          isDesktop: isDesktop,
        ),
        _buildFeatureCard(
          icon: Icons.people,
          title: 'Collaborate',
          description: 'Plan together in real-time',
          isDesktop: isDesktop,
        ),
        _buildFeatureCard(
          icon: Icons.public,
          title: 'Global Reach',
          description: 'Discover destinations worldwide',
          isDesktop: isDesktop,
        ),
        _buildFeatureCard(
          icon: Icons.camera_alt,
          title: 'Memories',
          description: 'Capture and relive moments',
          isDesktop: isDesktop,
        ),
      ],
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String description,
    required bool isDesktop,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: EdgeInsets.all(isDesktop ? 24 : 16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.35),
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryPurple.withValues(alpha: 0.85),
                      AppTheme.primaryBlue.withValues(alpha: 0.85),
                    ],
                  ),
                ),
                child: Icon(icon, size: 28, color: Colors.white),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: isDesktop ? 18 : 16,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                description,
                style: GoogleFonts.inter(
                  fontSize: isDesktop ? 14 : 12,
                  color: Colors.white.withValues(alpha: 0.85),
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNextButton(VoidCallback onNext, bool isDesktop) {
    return SizedBox(
      width: isDesktop ? 300 : double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: onNext,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AppTheme.primaryPurple,
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Next',
              style: GoogleFonts.inter(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward, size: 20),
          ],
        ),
      ),
    );
  }
}

// ==================== STEP 3: Login ====================
class _Step3Login extends StatelessWidget {
  final VoidCallback onStart;

  const _Step3Login({super.key, required this.onStart});

  @override
  Widget build(BuildContext context) {
    final isDesktop = PlatformUtils.isDesktopSize(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const Spacer(),
          Text(
            'Get Started',
            style: GoogleFonts.inter(
              fontSize: isDesktop ? 48 : 40,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              shadows: [
                Shadow(
                  color: Colors.black.withValues(alpha: 0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Sign in to start planning your next adventure',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: isDesktop ? 18 : 16,
              color: Colors.white.withValues(alpha: 0.9),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 48),
          SizedBox(
            width: isDesktop ? 400 : double.infinity,
            child: Column(
              children: [
                // Google Login
                _buildAuthButton(
                  label: 'Continue with Google',
                  isGoogle: true,
                  onPressed: () {
                    // TODO: Implement Google login
                  },
                ),
                const SizedBox(height: 14),
                // Apple Login
                _buildAuthButton(
                  label: 'Continue with Apple',
                  isApple: true,
                  onPressed: () {
                    // TODO: Implement Apple login
                  },
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    const Expanded(
                      child: Divider(color: Colors.white54, thickness: 1),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'or',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: Colors.white70,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Expanded(
                      child: Divider(color: Colors.white54, thickness: 1),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Start Journey
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: onStart,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryPurple,
                      foregroundColor: Colors.white,
                      elevation: 8,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Start Your Journey',
                          style: GoogleFonts.inter(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(Icons.arrow_forward, size: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          Text(
            'No credit card required · Free to start',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildAuthButton({
    required String label,
    required VoidCallback onPressed,
    bool isGoogle = false,
    bool isApple = false,
  }) {
    Color backgroundColor;
    Color textColor;

    if (isApple) {
      backgroundColor = Colors.black;
      textColor = Colors.white;
    } else {
      backgroundColor = Colors.white;
      textColor = Colors.black87;
    }

    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: isGoogle
                ? BorderSide(color: Colors.grey.shade300, width: 1.5)
                : BorderSide.none,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isGoogle)
              SvgPicture.asset(
                'assets/icons/google-logo.svg',
                height: 24,
                width: 24,
              )
            else if (isApple)
              SvgPicture.asset(
                'assets/icons/apple-logo.svg',
                height: 24,
                width: 24,
                colorFilter:
                    const ColorFilter.mode(Colors.white, BlendMode.srcIn),
              ),
            const SizedBox(width: 12),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
