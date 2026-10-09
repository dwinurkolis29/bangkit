import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/account/account_controller.dart';
import '../../../core/router/routes.dart';
import '../../../theme/theme.dart';
import '../../../widgets/widgets.dart';

/// Langkah akhir akun baru: konfirmasi nama panggilan, lalu mulai hari pertama.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _nick = TextEditingController(
    text: context.read<AccountController>().suggestedNickname,
  );

  @override
  void dispose() {
    _nick.dispose();
    super.dispose();
  }

  void _start() {
    context.read<AccountController>().completeProfile(_nick.text);
    Navigator.pushNamedAndRemoveUntil(context, Routes.home, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AccountController>().user;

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
                        const BkLabel('Akun baru · terhubung Google'),
                        const SizedBox(height: BkSpace.s18),
                        Text(
                          "Assalamu'alaikum".toUpperCase(),
                          style: BkType.display,
                        ),
                        const SizedBox(height: BkSpace.s18),
                        if (user != null)
                          Container(
                            padding: const EdgeInsets.all(BkSpace.s14),
                            decoration: const BoxDecoration(
                              color: BkColors.paper,
                              border: Border.fromBorderSide(
                                BorderSide(
                                  color: BkColors.lineSoft,
                                  width: BkBorderWidth.thin,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                BkAvatar(initials: user.initials, size: 56),
                                const SizedBox(width: BkSpace.s14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        user.displayName,
                                        style: BkType.itemTitle,
                                      ),
                                      const SizedBox(height: BkSpace.s2),
                                      Text(user.email, style: BkType.caption),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: BkSpace.s18),
                        BkTextField(
                          label: 'Nama panggilan',
                          controller: _nick,
                          maxLength: AccountController.maxNicknameLength,
                          helper: 'Dipakai di sapaan Beranda dan notifikasi.',
                          onSubmitted: (_) => _start(),
                        ),
                        const SizedBox(height: BkSpace.s18),
                        const BkBanner(
                          bold: '',
                          text:
                              'Hari berturut-turut tersimpan di akunmu, jadi tetap aman saat ganti ponsel.',
                        ),
                        const Spacer(),
                        const SizedBox(height: BkSpace.s24),
                        BkButton(
                          label: 'Mulai hari pertama',
                          onPressed: _start,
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
