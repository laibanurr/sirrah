import 'package:url_launcher/url_launcher.dart';

class BrandConfig {
  static const String whatsappNumber = '923047213319';
  static const String web3FormsAccessKey =
      '027d36be-21ad-428e-9a26-cbe66f610f62';

  // Campaign Banners
  static const String heroBannerUrl =
      'https://res.cloudinary.com/h22bqxiq/image/upload/v1795803338/front_banner.png';
  static const String midCampaignBannerUrl =
      'https://res.cloudinary.com/h22bqxiq/image/upload/v1795803311/middle_banner.png';

  // 3 Bottom Editorial Tiles
  static const String tile1ImageUrl =
      'https://res.cloudinary.com/h22bqxiq/image/upload/v1795803260/tile_1.png';
  static const String tile2ImageUrl =
      'https://res.cloudinary.com/h22bqxiq/image/upload/v1795803238/tile_2.png';
  static const String tile3ImageUrl =
      'https://res.cloudinary.com/h22bqxiq/image/upload/v1795803292/tile_3.png';

  // Social Handles
  static const String instagramUrl =
      'https://www.instagram.com/sirrahhofficial/';
  static const String tiktokUrl = 'https://www.tiktok.com/@sirrahofficial';
  static const String pinterestUrl =
      'https://www.pinterest.com/sirrahhofficial/';
  static const String xUrl = 'https://x.com/sirrahhofficial';
  static const String facebookUrl = 'https://www.facebook.com/sirrahhofficial';

  // 2026 Pakistan COD Fulfillment Pricing
  static const int codDeliveryFee = 250;
  static const int freeDeliveryThreshold = 5000;

  static String optimizedImageUrl(String url, {int width = 700}) {
    if (!url.contains('res.cloudinary.com') || !url.contains('/upload/')) {
      return url;
    }
    if (url.contains('/upload/w_')) return url;
    return url.replaceFirst('/upload/', '/upload/w_$width,q_auto,f_auto/');
  }

  static Future<void> openExternalLink(String url) async {
    try {
      final uri = Uri.parse(url);
      await launchUrl(
        uri,
        mode: LaunchMode.platformDefault,
        webOnlyWindowName: '_blank',
      );
    } catch (_) {}
  }

  static Future<void> openWhatsAppGeneral() async {
    final msg = Uri.encodeComponent(
      'Hi SIRRAH! I have a question about a 1-of-1 archive piece.',
    );
    await openExternalLink('https://wa.me/$whatsappNumber?text=$msg');
  }

  static Future<void> openWhatsAppOrderConfirm({
    required String orderId,
    required String customerName,
    required String city,
    required int total,
  }) async {
    final msg = Uri.encodeComponent(
      'Hi SIRRAH! Confirming my 1-of-1 COD order:\n'
      'Order Ref: $orderId\n'
      'Name: $customerName\n'
      'City: $city\n'
      'Total (COD): PKR $total',
    );
    await openExternalLink('https://wa.me/$whatsappNumber?text=$msg');
  }
}
