import 'package:flutter/material.dart';
import '../config/brand_config.dart';

class ConciergeButton extends StatelessWidget {
  final bool compact;

  const ConciergeButton({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black,
      elevation: 6,
      child: InkWell(
        onTap: () => _openConciergeDialog(context),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 14 : 20,
            vertical: compact ? 12 : 14,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.chat_bubble_outline, color: Colors.white, size: 15),
              SizedBox(width: 8),
              Text(
                'CONCIERGE',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  letterSpacing: 1.8,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openConciergeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        titlePadding: const EdgeInsets.fromLTRB(24, 22, 16, 8),
        contentPadding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'SIRRAH CONCIERGE',
              style: TextStyle(
                fontSize: 14,
                letterSpacing: 2,
                fontWeight: FontWeight.w800,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, size: 18),
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _faqItem(
                '1-OF-1 PRE-LOVED ARCHIVE',
                'Every piece is individually sourced, steamed, and verified 10/10 pristine. Once sold, it never restocks.',
              ),
              _faqItem(
                'HOW TO CHECK FIT',
                'Compare our flat-lay Chest (pit-to-pit) & Length inches against a jacket or sweater you already own.',
              ),
              _faqItem(
                'DELIVERY & COD',
                'PKR ${BrandConfig.codDeliveryFee} flat via TCS / Leopards COD across Pakistan (Free over PKR ${BrandConfig.freeDeliveryThreshold}).',
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    BrandConfig.openWhatsAppGeneral();
                  },
                  icon: const Icon(Icons.chat_outlined, size: 16),
                  label: const Text(
                    'ASK ON WHATSAPP',
                    style: TextStyle(fontSize: 11, letterSpacing: 1.8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _faqItem(String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 10,
              letterSpacing: 1.2,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            body,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black87,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}