import 'package:flutter/material.dart';
import '../config/brand_config.dart';
import '../providers/store_provider.dart';

class SirrahFooter extends StatefulWidget {
  const SirrahFooter({super.key});

  @override
  State<SirrahFooter> createState() => _SirrahFooterState();
}

class _SirrahFooterState extends State<SirrahFooter> {
  final _emailController = TextEditingController();
  bool _consentChecked = true;
  bool _subscribing = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSubscribe() async {
    if (!_consentChecked) return;
    setState(() => _subscribing = true);
    try {
      await subscribeNewsletterEmail(_emailController.text);
      _emailController.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.black,
            content: Text(
              'YOU ARE ON THE SIRRAH VIP DROP LIST.',
              style: TextStyle(color: Colors.white, fontSize: 11),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    } finally {
      if (mounted) setState(() => _subscribing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width >= 900;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade300)),
      ),
      child: isDesktop ? _buildDesktopFooter() : _buildMobileFooter(),
    );
  }

  Widget _buildDesktopFooter() {
    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 3,
                child: Container(
                  padding: const EdgeInsets.all(44),
                  decoration: BoxDecoration(
                    border: Border(
                      right: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                  child: Center(child: _buildBrandEmblem()),
                ),
              ),
              Expanded(
                flex: 3,
                child: Container(
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    border: Border(
                      right: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                  child: _buildSocialColumn(),
                ),
              ),
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.all(44),
                  child: _buildNewsletterColumn(),
                ),
              ),
            ],
          ),
        ),
        _buildBottomBar(),
      ],
    );
  }

  Widget _buildMobileFooter() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            children: [
              _buildBrandEmblem(),
              const SizedBox(height: 28),
              Divider(color: Colors.grey.shade300),
              const SizedBox(height: 24),
              _buildSocialColumn(),
              const SizedBox(height: 28),
              Divider(color: Colors.grey.shade300),
              const SizedBox(height: 24),
              _buildNewsletterColumn(),
            ],
          ),
        ),
        _buildBottomBar(),
      ],
    );
  }

  Widget _buildBrandEmblem() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.black,
            border: Border.all(color: Colors.black, width: 2),
          ),
          child: const Text(
            'SIRRAH',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w900,
              letterSpacing: 7,
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'CURATED 1-OF-1 ARCHIVE • EST. 2026',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 10,
            letterSpacing: 2,
            color: Colors.black,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _buildSocialColumn() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'FOLLOW @SIRRAHHOFFICIAL',
          style: TextStyle(
            color: Colors.black,
            fontSize: 11,
            letterSpacing: 2,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 22),
        // Row 1: Facebook, Instagram, X (Marc Jacobs style big icons)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _BigSocialIcon(
              tooltip: 'Facebook',
              onTap: () => BrandConfig.openExternalLink(BrandConfig.facebookUrl),
              child: const Icon(Icons.facebook, size: 30, color: Colors.black),
            ),
            const SizedBox(width: 28),
            _BigSocialIcon(
              tooltip: 'Instagram @sirrahhofficial',
              onTap: () =>
                  BrandConfig.openExternalLink(BrandConfig.instagramUrl),
              child: CustomPaint(
                size: const Size(26, 26),
                painter: _InstagramIconPainter(),
              ),
            ),
            const SizedBox(width: 28),
            _BigSocialIcon(
              tooltip: 'X @sirrahhofficial',
              onTap: () => BrandConfig.openExternalLink(BrandConfig.xUrl),
              child: const Text(
                '𝕏',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 27,
                  fontWeight: FontWeight.w900,
                  height: 1,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        // Row 2: TikTok, Pinterest, WhatsApp
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _BigSocialIcon(
              tooltip: 'TikTok @sirrahhofficial',
              onTap: () => BrandConfig.openExternalLink(BrandConfig.tiktokUrl),
              child: const Icon(
                Icons.music_note_rounded,
                size: 30,
                color: Colors.black,
              ),
            ),
            const SizedBox(width: 28),
            _BigSocialIcon(
              tooltip: 'Pinterest @sirrahhofficial',
              onTap: () =>
                  BrandConfig.openExternalLink(BrandConfig.pinterestUrl),
              child: Container(
                width: 27,
                height: 27,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Colors.black,
                  shape: BoxShape.circle,
                ),
                child: const Text(
                  'P',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 28),
            _BigSocialIcon(
              tooltip: 'WhatsApp Concierge',
              onTap: BrandConfig.openWhatsAppGeneral,
              child: const Icon(
                Icons.chat_bubble_rounded,
                size: 26,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNewsletterColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'JOIN THE ARCHIVE',
          style: TextStyle(
            color: Colors.black,
            fontSize: 14,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Early access to Drop 02 (Bags, Footwear & Objects) before pieces go public.',
          style: TextStyle(color: Colors.black87, fontSize: 12),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _emailController,
                decoration: const InputDecoration(
                  hintText: 'Email',
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              onPressed: _subscribing ? null : _handleSubscribe,
              child: Text(
                _subscribing ? '...' : 'SIGN UP',
                style: const TextStyle(fontSize: 11, letterSpacing: 2),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Checkbox(
              value: _consentChecked,
              activeColor: Colors.black,
              onChanged: (v) => setState(() => _consentChecked = v ?? true),
            ),
            const Expanded(
              child: Text(
                'Notify me before public 1-of-1 drops go live.',
                style: TextStyle(fontSize: 11, color: Colors.black87),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      color: Colors.black,
      child: const Text(
        '© 2026 SIRRAH ARCHIVE PAKISTAN • PKR 250 NATIONWIDE COD • FREE OVER PKR 5000',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Colors.white,
          fontSize: 9,
          letterSpacing: 1.5,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _BigSocialIcon extends StatelessWidget {
  final String tooltip;
  final VoidCallback onTap;
  final Widget child;

  const _BigSocialIcon({
    required this.tooltip,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: child,
        ),
      ),
    );
  }
}

class _InstagramIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;

    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(1.5, 1.5, size.width - 3, size.height - 3),
      const Radius.circular(7),
    );
    canvas.drawRRect(rect, paint);
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width * 0.23,
      paint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.74, size.height * 0.26),
      1.6,
      Paint()..color = Colors.black,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}