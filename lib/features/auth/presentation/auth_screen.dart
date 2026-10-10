import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/account/account_controller.dart';
import '../../../core/account/auth_gateway.dart';
import '../../../core/router/routes.dart';
import '../../../core/widgets/privacy_sheet.dart';
import '../../../theme/theme.dart';
import '../../../widgets/widgets.dart';

/// Masuk / Daftar dengan Google. Satu tombol untuk keduanya; akun baru menambah
/// satu langkah (nama panggilan). Bisa dilewati: aplikasi jalan penuh tanpa akun.
///
/// Dua asal: pembukaan pertama (ada tautan "Lewati" di kanan atas) atau dari
/// Pengaturan (ada panah kembali, tanpa Lewati).
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

enum _AuthError { none, network, other }

class _AuthScreenState extends State<AuthScreen> {
  bool _register = false;
  _AuthError _error = _AuthError.none;
  final _privacyTap = TapGestureRecognizer();

  @override
  void initState() {
    super.initState();
    _privacyTap.onTap = () => showPrivacySheet(context);
  }

  @override
  void dispose() {
    _privacyTap.dispose();
    super.dispose();
  }

  Future<void> _google() async {
    final account = context.read<AccountController>();
    if (account.isBusy) return;
    setState(() => _error = _AuthError.none);
    try {
      final outcome = await account.signInWithGoogle();
      if (!mounted) return;
      final next =
          outcome == SignInOutcome.newAccount ? Routes.profile : Routes.home;
      Navigator.pushNamedAndRemoveUntil(context, next, (_) => false);
    } on AuthCancelled {
      // Pengguna menutup pemilih akun: tidak ada pesan.
    } on AuthFailed catch (e) {
      debugPrint('Masuk gagal: $e');
      if (!mounted) return;
      setState(
        () => _error = e.network ? _AuthError.network : _AuthError.other,
      );
    }
  }

  /// Dari pembukaan pertama langsung ke Beranda (kartu izin muncul di sana).
  void _skip() {
    context.read<AccountController>().skip();
    Navigator.pushNamedAndRemoveUntil(context, Routes.home, (_) => false);
  }

  ({String eyebrow, String title, String sub}) _copy(bool fromSettings) {
    if (fromSettings) {
      return _register
          ? (
            eyebrow: 'Daftar · dari Pengaturan',
            title: 'Buat akun.',
            sub:
                'Hari berturut-turut di ponsel ini akan dipindahkan ke akun barumu.',
          )
          : (
            eyebrow: 'Masuk · dari Pengaturan',
            title: 'Simpan kemajuanmu.',
            sub:
                'Masuk agar hari berturut-turut di ponsel ini tersimpan ke akun dan tidak hilang saat ganti ponsel.',
          );
    }
    return _register
        ? (
          eyebrow: 'Daftar · akun baru',
          title: 'Mulai hari pertamamu.',
          sub:
              'Buat akun dengan Google. Tidak perlu kata sandi, cukup 1 menit sehari.',
        )
        : (
          eyebrow: 'Masuk',
          title: 'Selamat datang kembali.',
          sub: 'Masuk untuk melanjutkan hari berturut-turutmu.',
        );
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<AccountController>().isBusy;
    final fromSettings = Navigator.canPop(context);
    final copy = _copy(fromSettings);

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder:
              (context, box) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  BkSpace.s18,
                  BkSpace.s8,
                  BkSpace.s18,
                  BkSpace.s24,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: box.maxHeight - BkSpace.s8 - BkSpace.s24,
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _TopBar(
                          eyebrow: copy.eyebrow,
                          onBack:
                              fromSettings
                                  ? () => Navigator.pop(context)
                                  : null,
                          onSkip: fromSettings || busy ? null : _skip,
                        ),
                        const SizedBox(height: BkSpace.s16),
                        Text(copy.title.toUpperCase(), style: BkType.displayLg),
                        const SizedBox(height: BkSpace.s16),
                        Text(
                          copy.sub,
                          style: BkType.body.copyWith(color: BkColors.inkSoft),
                        ),
                        const SizedBox(height: BkSpace.s16),
                        const _SampleCard(),
                        const Spacer(),
                        const SizedBox(height: BkSpace.s16),
                        if (_error != _AuthError.none && !busy) ...[
                          _error == _AuthError.network
                              ? const BkAlertBox(
                                icon: Icons.wifi_off_sharp,
                                bold: 'Tidak ada koneksi internet.',
                                text:
                                    'Sambungkan ke Wi-Fi atau data seluler, lalu coba lagi.',
                              )
                              : const BkAlertBox(
                                icon: Icons.error_sharp,
                                bold: 'Gagal masuk dengan Google.',
                                text:
                                    'Terjadi kesalahan di pihak kami. Coba lagi beberapa saat lagi.',
                              ),
                          const SizedBox(height: BkSpace.s16),
                        ],
                        Opacity(
                          opacity: busy ? 0.6 : 1,
                          child: BkButton(
                            label:
                                busy
                                    ? 'Menghubungkan…'
                                    : (_register
                                        ? 'Daftar dengan Google'
                                        : 'Masuk dengan Google'),
                            variant: BkButtonVariant.google,
                            leading: busy ? null : const BkGoogleLogo(),
                            onPressed: busy ? null : _google,
                          ),
                        ),
                        const SizedBox(height: BkSpace.s10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _register
                                  ? 'Sudah punya akun?'
                                  : 'Belum punya akun?',
                              style: BkType.bodySm.copyWith(
                                color: BkColors.inkSoft,
                              ),
                            ),
                            const SizedBox(width: BkSpace.s6),
                            BkPressable(
                              onTap:
                                  busy
                                      ? null
                                      : () => setState(() {
                                        _register = !_register;
                                        _error = _AuthError.none;
                                      }),
                              builder:
                                  (context, _) => Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: BkSpace.s4,
                                      vertical: BkSpace.s14,
                                    ),
                                    child: Text(
                                      _register ? 'Masuk' : 'Daftar',
                                      style: BkType.bodySm.copyWith(
                                        fontWeight: FontWeight.w700,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: BkSpace.s6),
                        Text.rich(
                          TextSpan(
                            text:
                                'Dengan melanjutkan, kamu menyetujui Ketentuan Layanan dan ',
                            children: [
                              TextSpan(
                                text: 'Kebijakan Privasi',
                                recognizer: _privacyTap,
                                style: const TextStyle(
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                              const TextSpan(text: ' Bangkit.'),
                            ],
                          ),
                          textAlign: TextAlign.center,
                          style: BkType.caption,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
        ),
      ),
    );
  }
}

/// Baris atas: panah kembali (dari Pengaturan), eyebrow, dan tautan Lewati
/// (pembukaan pertama).
class _TopBar extends StatelessWidget {
  const _TopBar({required this.eyebrow, this.onBack, this.onSkip});

  final String eyebrow;
  final VoidCallback? onBack;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: BkSize.tap),
      child: Row(
        children: [
          if (onBack != null) ...[
            BkIconButton(
              icon: Icons.arrow_back_sharp,
              semanticLabel: 'Kembali ke Pengaturan',
              onPressed: onBack,
            ),
            const SizedBox(width: BkSpace.s12),
          ],
          Expanded(child: BkLabel(eyebrow)),
          if (onBack == null)
            BkPressable(
              onTap: onSkip,
              builder:
                  (context, _) => Container(
                    constraints: const BoxConstraints(minHeight: BkSize.tap),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: BkSpace.s4),
                    child: Text(
                      'Lewati',
                      style: BkType.button.copyWith(
                        fontSize: 13,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
            ),
        ],
      ),
    );
  }
}

/// Kartu contoh hadist di kertas bergaris (hiasan layar Masuk).
class _SampleCard extends StatelessWidget {
  const _SampleCard();

  @override
  Widget build(BuildContext context) {
    return BkPaper(
      binder: true,
      border: BkBorders.all,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(38, 14, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'أَحَبُّ الْأَعْمَالِ إِلَى اللَّهِ أَدْوَمُهَا وَإِنْ قَلَّ',
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: BkType.arabic.copyWith(fontSize: 24, height: 44 / 24),
              locale: const Locale('ar'),
            ),
            const SizedBox(height: BkSpace.s10),
            Text(
              'Amalan yang paling dicintai Allah adalah yang paling terus-menerus, meskipun sedikit.',
              style: BkType.body.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: BkSpace.s10),
            Text('HR. Bukhari 6464 · Muslim 783', style: BkType.caption),
          ],
        ),
      ),
    );
  }
}
