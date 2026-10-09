import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:provider/provider.dart';

import '../../../core/account/account_controller.dart';
import '../../../core/account/auth_gateway.dart';
import '../../../core/config/app_config.dart';
import '../../../core/router/routes.dart';
import '../../../core/widgets/privacy_sheet.dart';
import '../../../theme/theme.dart';
import '../../../widgets/widgets.dart';
import 'widgets/google_logo.dart';

/// Masuk / Daftar dengan Google. Satu tombol untuk keduanya; akun baru menambah
/// satu langkah (nama panggilan). Bisa dilewati: aplikasi jalan penuh tanpa akun.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _register = false;
  bool _error = false;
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
    setState(() => _error = false);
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
      if (mounted) setState(() => _error = true);
    }
  }

  /// "Lewati": dari pembukaan pertama langsung ke Beranda; dari Pengaturan kembali saja.
  void _skip() {
    final account = context.read<AccountController>();
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      account.skip();
      Navigator.pushNamedAndRemoveUntil(context, Routes.home, (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<AccountController>().isBusy;
    final reg = _register;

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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: BkLabel(
                                reg ? 'Daftar · akun baru' : 'Masuk',
                              ),
                            ),
                            const SizedBox(width: BkSpace.s8),
                            BkLabel(
                              '${AppConfig.appName} · v${AppConfig.version}',
                            ),
                          ],
                        ),
                        const SizedBox(height: BkSpace.s16),
                        Text(
                          (reg
                                  ? 'Mulai hari pertamamu.'
                                  : 'Selamat datang kembali.')
                              .toUpperCase(),
                          style: BkType.displayLg,
                        ),
                        const SizedBox(height: BkSpace.s16),
                        Text(
                          reg
                              ? 'Buat akun dengan Google. Tidak perlu kata sandi, cukup 1 menit sehari.'
                              : 'Masuk untuk melanjutkan hari berturut-turutmu.',
                          style: BkType.body.copyWith(color: BkColors.inkSoft),
                        ),
                        const SizedBox(height: BkSpace.s16),
                        const _SampleCard(),
                        const Spacer(),
                        const SizedBox(height: BkSpace.s16),
                        if (_error && !busy) ...[
                          const BkAlertBox(
                            icon: Icons.error_sharp,
                            bold: 'Gagal masuk dengan Google.',
                            text: 'Periksa koneksi internet lalu coba lagi.',
                          ),
                          const SizedBox(height: BkSpace.s16),
                        ],
                        Opacity(
                          opacity: busy ? 0.6 : 1,
                          child: BkButton(
                            label:
                                busy
                                    ? 'Menghubungkan…'
                                    : (reg
                                        ? 'Daftar dengan Google'
                                        : 'Masuk dengan Google'),
                            variant: BkButtonVariant.google,
                            leading: busy ? null : const GoogleLogo(),
                            onPressed: busy ? null : _google,
                          ),
                        ),
                        const SizedBox(height: BkSpace.s10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              reg ? 'Sudah punya akun?' : 'Belum punya akun?',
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
                                        _register = !reg;
                                        _error = false;
                                      }),
                              builder:
                                  (context, _) => Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: BkSpace.s4,
                                      vertical: BkSpace.s14,
                                    ),
                                    child: Text(
                                      reg ? 'Masuk' : 'Daftar',
                                      style: BkType.bodySm.copyWith(
                                        fontWeight: FontWeight.w700,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                            ),
                          ],
                        ),
                        BkButton(
                          label: 'Lewati, pakai tanpa akun',
                          variant: BkButtonVariant.text,
                          onPressed: busy ? null : _skip,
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
