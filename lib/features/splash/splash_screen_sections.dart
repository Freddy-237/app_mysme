part of 'splash_screen.dart';

extension _SplashScreenSections on _SplashScreenState {
  Widget _buildBody() {
    return Center(
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/logo.png',
              width: 120,
              height: 120,
              semanticLabel: 'MystMe',
            ),
            const SizedBox(height: 16),
            const Text(
              'MystMe',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF512D89),
              ),
            ),
            const SizedBox(height: 32),
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF9B6DFF)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
