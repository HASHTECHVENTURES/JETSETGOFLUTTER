import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../utils/platform_utils.dart';
import 'dashboard_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = PlatformUtils.isDesktopSize(context);
    final isTablet = PlatformUtils.isTabletSize(context);

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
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
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isDesktop ? 1100 : double.infinity,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 32),
                      _buildLogo(),
                      const SizedBox(height: 56),
                      _buildHeroText(isDesktop: isDesktop, isTablet: isTablet),
                      const SizedBox(height: 24),
                      _buildSubtitle(isDesktop: isDesktop),
                      SizedBox(height: isDesktop ? 64 : 48),
                      _buildFeatureGrid(isDesktop: isDesktop, isTablet: isTablet),
                      SizedBox(height: isDesktop ? 64 : 48),
                      _buildAuthSection(context, isDesktop: isDesktop),
                      SizedBox(height: isDesktop ? 32 : 24),
                      _buildFooterText(isDesktop: isDesktop),
                      SizedBox(height: isDesktop ? 120 : 100),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Align(
      alignment: Alignment.topLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFA855F7), Color(0xFF60A5FA)],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.35), width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
            BoxShadow(
              color: Colors.white.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'JETSET',
              style: GoogleFonts.poppins(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 2.5,
                shadows: [
                  Shadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroText({required bool isDesktop, required bool isTablet}) {
    final double fontSize = isDesktop
        ? 80
        : isTablet
            ? 72
            : 60;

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
            color: Colors.black.withOpacity(0.35),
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
            color: Colors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: Colors.white.withOpacity(0.25),
              width: 1.2,
            ),
          ),
          child: Text(
            'Experience the future of travel planning with AI-powered insights, collaborative tools, and seamless journey management.',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: isDesktop ? 20 : 18,
              color: Colors.white,
              height: 1.6,
              letterSpacing: 0.3,
              fontWeight: FontWeight.w600,
              shadows: [
                Shadow(
                  color: Colors.black.withOpacity(0.35),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureGrid({required bool isDesktop, required bool isTablet}) {
    final double aspectRatio = isDesktop ? 0.9 : (isTablet ? 0.85 : 0.8);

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
          isTablet: isTablet,
        ),
        _buildFeatureCard(
          icon: Icons.public,
          title: 'Global Reach',
          description: 'Discover destinations worldwide',
          isDesktop: isDesktop,
          isTablet: isTablet,
        ),
        _buildFeatureCard(
          icon: Icons.people,
          title: 'Collaborate',
          description: 'Plan together in real-time',
          isDesktop: isDesktop,
          isTablet: isTablet,
        ),
        _buildFeatureCard(
          icon: Icons.camera_alt,
          title: 'Memories',
          description: 'Capture and relive moments',
          isDesktop: isDesktop,
          isTablet: isTablet,
        ),
      ],
    );
  }

  Widget _buildAuthSection(BuildContext context, {required bool isDesktop}) {
    return SizedBox(
      width: isDesktop ? 520 : double.infinity,
      child: Column(
        children: [
          _buildAuthButton(
            context,
            icon: Icons.g_mobiledata,
            label: 'Continue with Google',
            onPressed: () {},
            isDesktop: isDesktop,
            isGoogle: true,
          ),
          SizedBox(height: isDesktop ? 16 : 14),
          _buildAuthButton(
            context,
            icon: Icons.apple,
            label: 'Continue with Apple',
            onPressed: () {},
            isDesktop: isDesktop,
            isApple: true,
          ),
          SizedBox(height: isDesktop ? 20 : 18),
          Row(
            children: [
              const Expanded(
                child: Divider(color: Colors.white54, thickness: 1),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: isDesktop ? 18 : 12),
                child: Text(
                  'or',
                  style: GoogleFonts.inter(
                    fontSize: isDesktop ? 14 : 13,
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
          SizedBox(height: isDesktop ? 20 : 18),
          _buildStartJourneyButton(context, isDesktop),
        ],
      ),
    );
  }

  Widget _buildFooterText({required bool isDesktop}) {
    return Text(
      'No credit card required · Free to start · Join 50,000+ travelers',
      textAlign: TextAlign.center,
      style: GoogleFonts.inter(
        fontSize: isDesktop ? 14 : 12,
        color: Colors.white70,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.2,
      ),
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String description,
    required bool isDesktop,
    required bool isTablet,
  }) {
    final double titleFontSize = isDesktop ? 19 : (isTablet ? 18 : 17);
    final double descriptionFontSize = isDesktop ? 15 : (isTablet ? 14 : 13);
    final double verticalPadding = isDesktop ? 28 : (isTablet ? 24 : 20);
    final double horizontalPadding = isDesktop ? 20 : 16;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: EdgeInsets.symmetric(
              vertical: verticalPadding, horizontal: horizontalPadding),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.25),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withOpacity(0.4),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryPurple.withOpacity(0.8),
                      AppTheme.primaryBlue.withOpacity(0.8),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  icon,
                  size: 32,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: titleFontSize,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 0.2,
                   shadows: [
                    Shadow(
                      color: Colors.black.withOpacity(0.35),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                description,
                style: GoogleFonts.inter(
                  fontSize: descriptionFontSize,
                  color: Colors.white.withOpacity(0.8),
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAuthButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    bool isDesktop = false,
    bool isGoogle = false,
    bool isApple = false,
  }) {
    Color backgroundColor;
    Color textColor;

    if (isApple) {
      backgroundColor = Colors.black;
      textColor = Colors.white;
    } else if (isGoogle) {
      backgroundColor = Colors.white;
      textColor = Colors.black87;
    } else {
      backgroundColor = Colors.white.withOpacity(0.9);
      textColor = AppTheme.textPrimary;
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
                colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
              )
            else
              Icon(icon, size: 22),
            const SizedBox(width: 12),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: isDesktop ? 17 : 16,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStartJourneyButton(
    BuildContext context, [
    bool isDesktop = false,
  ]) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const DashboardPage()),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AppTheme.primaryPurple,
          elevation: 8,
          shadowColor: Colors.black.withValues(alpha: 0.4),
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
                fontSize: isDesktop ? 17 : 16,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(width: 10),
            const Icon(Icons.arrow_forward, size: 20),
          ],
        ),
      ),
    );
  }
}

// Custom Painters for Google and Apple logos
class GoogleGShapePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..color = const Color(0xFF4285F4);

    // Draw the G shape
    final path = Path()
      ..moveTo(size.width * 0.6, size.height * 0.2)
      ..lineTo(size.width * 0.3, size.height * 0.2)
      ..arcToPoint(
        Offset(size.width * 0.2, size.height * 0.5),
        radius: Radius.circular(size.width * 0.1),
        clockwise: false,
      )
      ..lineTo(size.width * 0.2, size.height * 0.5)
      ..lineTo(size.width * 0.5, size.height * 0.5)
      ..lineTo(size.width * 0.5, size.height * 0.4)
      ..lineTo(size.width * 0.35, size.height * 0.4)
      ..lineTo(size.width * 0.35, size.height * 0.3)
      ..lineTo(size.width * 0.5, size.height * 0.3)
      ..lineTo(size.width * 0.5, size.height * 0.2)
      ..lineTo(size.width * 0.6, size.height * 0.2)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class AppleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.white;

    // Apple logo - main body
    final bodyPath = Path()
      ..moveTo(size.width * 0.5, size.height * 0.15)
      ..cubicTo(
        size.width * 0.4,
        size.height * 0.15,
        size.width * 0.3,
        size.height * 0.25,
        size.width * 0.3,
        size.height * 0.4,
      )
      ..cubicTo(
        size.width * 0.3,
        size.height * 0.55,
        size.width * 0.4,
        size.height * 0.65,
        size.width * 0.5,
        size.height * 0.7,
      )
      ..cubicTo(
        size.width * 0.6,
        size.height * 0.65,
        size.width * 0.7,
        size.height * 0.55,
        size.width * 0.7,
        size.height * 0.4,
      )
      ..cubicTo(
        size.width * 0.7,
        size.height * 0.25,
        size.width * 0.6,
        size.height * 0.15,
        size.width * 0.5,
        size.height * 0.15,
      )
      ..close();

    canvas.drawPath(bodyPath, paint);

    // Apple leaf
    final leafPath = Path()
      ..moveTo(size.width * 0.5, size.height * 0.7)
      ..cubicTo(
        size.width * 0.48,
        size.height * 0.72,
        size.width * 0.45,
        size.height * 0.78,
        size.width * 0.45,
        size.height * 0.85,
      )
      ..cubicTo(
        size.width * 0.45,
        size.height * 0.9,
        size.width * 0.48,
        size.height * 0.92,
        size.width * 0.5,
        size.height * 0.9,
      )
      ..cubicTo(
        size.width * 0.52,
        size.height * 0.92,
        size.width * 0.55,
        size.height * 0.9,
        size.width * 0.55,
        size.height * 0.85,
      )
      ..cubicTo(
        size.width * 0.55,
        size.height * 0.78,
        size.width * 0.52,
        size.height * 0.72,
        size.width * 0.5,
        size.height * 0.7,
      )
      ..close();

    canvas.drawPath(leafPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
