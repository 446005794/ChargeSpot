
import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../main.dart';

class DriverPaymentScreen extends StatefulWidget {
  const DriverPaymentScreen({super.key});

  @override
  State<DriverPaymentScreen> createState() =>
      _DriverPaymentScreenState();
}

class _DriverPaymentScreenState
    extends State<DriverPaymentScreen> {
  final PageController _pageController =
      PageController(viewportFraction: 0.88);

  int _selectedIndex = 0;
  bool _busy = false;

  bool get isDark =>
      Theme.of(context).brightness == Brightness.dark;

  Color get accent => isDark
      ? const Color(0xFF38D9FF)
      : const Color(0xFF3675FF);

  Color get background => isDark
      ? const Color(0xFF070D19)
      : const Color(0xFFF0F5FC);

  Color get surface => isDark
      ? const Color(0xFF101C30)
      : Colors.white;

  Color get foreground => isDark
      ? const Color(0xFFF1F6FF)
      : const Color(0xFF10203A);

  Color get secondary => isDark
      ? const Color(0xFF8C9EBB)
      : const Color(0xFF60718B);

  CollectionReference<Map<String, dynamic>>
      _methods(String uid) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('paymentMethods');
  }

  DocumentReference<Map<String, dynamic>>
      _settings(String uid) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('walletSettings')
        .doc('preferences');
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _message(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _execute(
    Future<void> Function() operation,
    String success,
  ) async {
    if (_busy) return;

    setState(() => _busy = true);

    try {
      await operation();
      _message(success);
    } catch (_) {
      _message('Unable to complete the request. Try again.');
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _addOrEdit(
    String uid, {
    QueryDocumentSnapshot<Map<String, dynamic>>? document,
  }) async {
    String type =
        document?.data()['type']?.toString() ?? 'Demo Visa';

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, updateDialog) {
            return AlertDialog(
              backgroundColor: surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(26),
              ),
              title: Text(
                document == null
                    ? 'Add payment method'
                    : 'Edit payment method',
                style: TextStyle(color: foreground),
              ),
              content: SizedBox(
                width: 380,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Choose a simulated payment method.',
                      style: TextStyle(color: secondary),
                    ),
                    const SizedBox(height: 22),
                    DropdownButtonFormField<String>(
                      initialValue: type,
                      dropdownColor: surface,
                      decoration: const InputDecoration(
                        labelText: 'Payment type',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Demo Visa',
                          child: Text('Demo Visa'),
                        ),
                        DropdownMenuItem(
                          value: 'Demo Mastercard',
                          child: Text('Demo Mastercard'),
                        ),
                        DropdownMenuItem(
                          value: 'Demo Digital Wallet',
                          child: Text('Demo Digital Wallet'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          updateDialog(() => type = value);
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.shield_outlined,
                            color: accent,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Simulation only. No real card '
                              'numbers or bank details required.',
                              style: TextStyle(
                                color: secondary,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () =>
                      Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () =>
                      Navigator.pop(dialogContext, type),
                  child: Text(
                    document == null
                        ? 'Add Method'
                        : 'Save Changes',
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == null || !mounted) return;

    final last4 = result == 'Demo Visa'
        ? '4242'
        : result == 'Demo Mastercard'
            ? '5556'
            : '0001';

    await _execute(() async {
      if (document != null) {
        await document.reference.update({
          'type': result,
          'last4': last4,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        final reference = _methods(uid).doc();

        await FirebaseFirestore.instance.runTransaction(
          (transaction) async {
            final settings =
                await transaction.get(_settings(uid));

            transaction.set(reference, {
              'type': result,
              'last4': last4,
              'simulated': true,
              'createdAt': FieldValue.serverTimestamp(),
            });

            if (settings.data()?['primaryMethodId'] == null) {
              transaction.set(
                _settings(uid),
                {'primaryMethodId': reference.id},
                SetOptions(merge: true),
              );
            }
          },
        );
      }
    }, document == null
        ? 'Payment method added.'
        : 'Payment method updated.');
  }

  Future<void> _setPrimary(
    String uid,
    String methodId,
  ) async {
    await _execute(() async {
      await FirebaseFirestore.instance.runTransaction(
        (transaction) async {
          final method = await transaction.get(
            _methods(uid).doc(methodId),
          );

          if (!method.exists) {
            throw StateError('Method not found');
          }

          transaction.set(
            _settings(uid),
            {'primaryMethodId': methodId},
            SetOptions(merge: true),
          );
        },
      );
    }, 'Primary payment method updated.');
  }

  Future<void> _deleteMethod(
    String uid,
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove payment method?'),
        content: const Text(
          'This simulated payment method will be removed '
          'from your wallet.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Remove',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    await _execute(() async {
      await FirebaseFirestore.instance.runTransaction(
        (transaction) async {
          final settings =
              await transaction.get(_settings(uid));

          transaction.delete(document.reference);

          if (settings.data()?['primaryMethodId'] ==
              document.id) {
            transaction.set(
              _settings(uid),
              {'primaryMethodId': null},
              SetOptions(merge: true),
            );
          }
        },
      );

      if (mounted) {
        setState(() => _selectedIndex = 0);

        if (_pageController.hasClients) {
          _pageController.jumpToPage(0);
        }
      }
    }, 'Payment method removed.');
  }

  Widget _header() {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_rounded,
            color: foreground,
          ),
        ),
        const Spacer(),
        Icon(Icons.bolt_rounded, color: accent, size: 30),
        Text(
          'ChargeSpot',
          style: TextStyle(
            color: foreground,
            fontSize: 23,
            fontWeight: FontWeight.w800,
          ),
        ),
        const Spacer(),
        IconButton(
          onPressed: () =>
              ChargeSpotApp.of(context).toggleTheme(),
          icon: Icon(
            isDark
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined,
            color: accent,
          ),
        ),
      ],
    );
  }

  Widget _hero() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Stack(
        children: [
          Positioned(
            right: 5,
            top: 5,
            child: Icon(
              Icons.account_balance_wallet_outlined,
              size: 105,
              color: accent.withValues(alpha: 0.09),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'D I G I T A L   W A L L E T',
                style: TextStyle(
                  color: accent,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              RichText(
                text: TextSpan(
                  style: TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1.8,
                    color: foreground,
                  ),
                  children: [
                    const TextSpan(text: 'Your '),
                    TextSpan(
                      text: 'Wallet.',
                      style: TextStyle(color: accent),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Seamless charging.\nEffortless payments.',
                style: TextStyle(
                  color: secondary,
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _digitalCard(
    Map<String, dynamic> data,
    bool primary,
  ) {
    final type = data['type']?.toString() ?? 'Demo Visa';
    final last4 = data['last4']?.toString() ?? '4242';

    final mastercard = type == 'Demo Mastercard';
    final wallet = type == 'Demo Digital Wallet';

    final cardAccent = mastercard
        ? const Color(0xFFB59AFF)
        : wallet
            ? const Color(0xFF51E5BB)
            : const Color(0xFF38D9FF);

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 20,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(27),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  const Color(0xFF173C65),
                  const Color(0xFF081325),
                  const Color(0xFF102C42),
                ]
              : [
                  const Color(0xFF4779C9),
                  const Color(0xFF19396B),
                  const Color(0xFF14223F),
                ],
        ),
        border: Border.all(
          color: cardAccent.withValues(alpha: 0.85),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: cardAccent.withValues(alpha: 0.22),
            blurRadius: 25,
            spreadRadius: 1,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _WalletWavePainter(cardAccent),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.bolt_rounded,
                        color: cardAccent,
                        size: 27,
                      ),
                      const Text(
                        'ChargeSpot',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.contactless_outlined,
                        color: Colors.white,
                        size: 29,
                      ),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    width: 44,
                    height: 33,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(7),
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFF3F6FA),
                          Color(0xFF8295AF),
                        ],
                      ),
                    ),
                    child: CustomPaint(
                      painter: _WalletChipPainter(),
                    ),
                  ),
                  const SizedBox(height: 18),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '••••  ••••  ••••  $last4',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              primary
                                  ? 'PRIMARY • SIMULATED'
                                  : 'SIMULATED PAYMENT',
                              style: TextStyle(
                                color: cardAccent,
                                fontSize: 9,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              type,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (mastercard)
                        SizedBox(
                          width: 52,
                          height: 34,
                          child: Stack(
                            children: [
                              Positioned(
                                left: 0,
                                child: CircleAvatar(
                                  radius: 16,
                                  backgroundColor: cardAccent,
                                ),
                              ),
                              const Positioned(
                                right: 0,
                                child: CircleAvatar(
                                  radius: 16,
                                  backgroundColor:
                                      Color(0x99FFFFFF),
                                ),
                              ),
                            ],
                          ),
                        )
                      else if (wallet)
                        Icon(
                          Icons.wallet_outlined,
                          color: cardAccent,
                          size: 35,
                        )
                      else
                        const Text(
                          'VISA',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _action(
    IconData icon,
    String label,
    VoidCallback? onTap,
  ) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Material(
          color: surface,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: _busy ? null : onTap,
            child: Container(
              height: 90,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: accent.withValues(alpha: 0.15),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: accent, size: 26),
                  const SizedBox(height: 9),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: foreground,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _methodTile(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
    bool primary,
    VoidCallback onTap,
  ) {
    final data = document.data();
    final type = data['type']?.toString() ?? 'Demo Card';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: accent.withValues(
            alpha: primary ? 0.8 : 0.15,
          ),
        ),
      ),
      child: Material(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 10,
          ),
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              type.contains('Wallet')
                  ? Icons.wallet_outlined
                  : Icons.credit_card_rounded,
              color: accent,
            ),
          ),
          title: Text(
            type,
            style: TextStyle(
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Text(
            'Ending in ${data['last4']} · Simulated',
            style: TextStyle(
              color: secondary,
              fontSize: 12,
            ),
          ),
          trailing: Icon(
            primary
                ? Icons.check_circle_rounded
                : Icons.chevron_right_rounded,
            color: accent,
          ),
          onTap: onTap,
        ),
      ),
    );
  }

  Widget _emptyWallet(String uid) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: accent.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent.withValues(alpha: 0.08),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.12),
                  blurRadius: 40,
                ),
              ],
            ),
            child: Icon(
              Icons.account_balance_wallet_outlined,
              color: accent,
              size: 65,
            ),
          ),
          const SizedBox(height: 25),
          Text(
            'Your wallet awaits.',
            style: TextStyle(
              color: foreground,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Add your first simulated payment method '
            'to get ready for your next journey.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: secondary,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 25),
          _addButton(uid),
        ],
      ),
    );
  }

  Widget _addButton(String uid) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.25),
            blurRadius: 22,
          ),
        ],
      ),
      child: FilledButton.icon(
        onPressed: _busy ? null : () => _addOrEdit(uid),
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: isDark
              ? const Color(0xFF071321)
              : Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        icon: const Icon(Icons.add_circle_outline),
        label: const Text(
          'Add Payment Method',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  Widget _securityNote() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shield_outlined,
            color: secondary,
            size: 20,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              'Simulated payments only · No real charges',
              style: TextStyle(
                color: secondary,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _walletContent(
    String uid,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
    String? primaryId,
  ) {
    final index = docs.isEmpty
        ? 0
        : _selectedIndex.clamp(0, docs.length - 1).toInt();

    final selected = docs.isEmpty ? null : docs[index];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 850),
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            _header(),
            _hero(),

            if (_busy) const LinearProgressIndicator(),

            if (docs.isEmpty)
              _emptyWallet(uid)
            else ...[
              SizedBox(
                height: 280,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: docs.length,
                  onPageChanged: (value) {
                    setState(() => _selectedIndex = value);
                  },
                  itemBuilder: (context, i) {
                    return _digitalCard(
                      docs[i].data(),
                      docs[i].id == primaryId,
                    );
                  },
                ),
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  docs.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: i == index ? 24 : 7,
                    height: 7,
                    margin: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: i == index
                          ? accent
                          : secondary.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 26),

              Row(
                children: [
                  _action(
                    Icons.add_card_rounded,
                    'Add Method',
                    () => _addOrEdit(uid),
                  ),
                  _action(
                    Icons.edit_outlined,
                    'Edit',
                    () => _addOrEdit(
                      uid,
                      document: selected!,
                    ),
                  ),
                  _action(
                    Icons.delete_outline_rounded,
                    'Delete',
                    () => _deleteMethod(uid, selected!),
                  ),
                  _action(
                    Icons.star_outline_rounded,
                    'Set Primary',
                    () => _setPrimary(uid, selected!.id),
                  ),
                ],
              ),

              const SizedBox(height: 34),

              Text(
                'Payment Methods (${docs.length})',
                style: TextStyle(
                  color: foreground,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 18),

              ...List.generate(
                docs.length,
                (i) => _methodTile(
                  docs[i],
                  docs[i].id == primaryId,
                  () {
                    setState(() => _selectedIndex = i);

                    if (_pageController.hasClients) {
                      _pageController.animateToPage(
                        i,
                        duration:
                            const Duration(milliseconds: 350),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                ),
              ),

              const SizedBox(height: 15),

              _addButton(uid),
            ],

            _securityNote(),
          ],
        ),
      ),
    );
  }

  Widget _error() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline_rounded,
            color: accent,
            size: 45,
          ),
          const SizedBox(height: 15),
          Text(
            'Unable to load your wallet.',
            style: TextStyle(color: foreground),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Go Back'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: user == null
            ? _error()
            : StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                stream: _settings(user.uid).snapshots(),
                builder: (context, settingsSnapshot) {
                  if (settingsSnapshot.hasError) {
                    return _error();
                  }

                  if (!settingsSnapshot.hasData) {
                    return Center(
                      child: CircularProgressIndicator(
                        color: accent,
                      ),
                    );
                  }

                  final primaryId = settingsSnapshot.data
                      ?.data()?['primaryMethodId'] as String?;

                  return StreamBuilder<
                      QuerySnapshot<Map<String, dynamic>>>(
                    stream: _methods(user.uid)
                        .orderBy('createdAt')
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return _error();
                      }

                      if (!snapshot.hasData) {
                        return Center(
                          child: CircularProgressIndicator(
                            color: accent,
                          ),
                        );
                      }

                      return _walletContent(
                        user.uid,
                        snapshot.data!.docs,
                        primaryId,
                      );
                    },
                  );
                },
              ),
      ),
    );
  }
}

class _WalletWavePainter extends CustomPainter {
  final Color accent;

  _WalletWavePainter(this.accent);

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < 24; i++) {
      final offset = i * 3.5;

      final path = Path()
        ..moveTo(-20, size.height * 0.88 + offset)
        ..cubicTo(
          size.width * 0.40,
          size.height * 0.92 + offset,
          size.width * 0.62,
          -size.height * 0.25 + offset,
          size.width + 20,
          size.height * 0.35 + offset,
        );

      final paint = Paint()
        ..color = accent.withValues(
          alpha: i == 0 ? 0.65 : 0.045,
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = i == 0 ? 2.0 : 1.0;

      canvas.drawPath(path, paint);
    }

    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          accent.withValues(alpha: 0.24),
          accent.withValues(alpha: 0),
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.8, size.height * 0.7),
          radius: size.width * 0.55,
        ),
      );

    canvas.drawRect(Offset.zero & size, glow);
  }

  @override
  bool shouldRepaint(covariant _WalletWavePainter oldDelegate) {
    return oldDelegate.accent != accent;
  }
}

class _WalletChipPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF566B82)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(0, size.height * 0.33),
      Offset(size.width, size.height * 0.33),
      paint,
    );

    canvas.drawLine(
      Offset(0, size.height * 0.66),
      Offset(size.width, size.height * 0.66),
      paint,
    );

    canvas.drawLine(
      Offset(size.width * 0.33, 0),
      Offset(size.width * 0.33, size.height),
      paint,
    );

    canvas.drawLine(
      Offset(size.width * 0.66, 0),
      Offset(size.width * 0.66, size.height),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _WalletChipPainter oldDelegate) {
    return false;
  }
}
