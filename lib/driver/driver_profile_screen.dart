
import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../main.dart';
import 'driver_vehicles_screen.dart';
import 'driver_payment_screen.dart';
class DriverProfileScreen extends StatefulWidget {
  const DriverProfileScreen({super.key});

  @override
  State<DriverProfileScreen> createState() =>
      _DriverProfileScreenState();
}

class _DriverProfileScreenState
    extends State<DriverProfileScreen> {

  static const neon = Color(0xFF38D9FF);
  static const blue = Color(0xFF3675FF);

  bool get isDark =>
      Theme.of(context).brightness == Brightness.dark;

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

  Color get accent => isDark ? neon : blue;

  User? get user => FirebaseAuth.instance.currentUser;

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _editProfile(
    String name,
    String phone,
  ) async {
    final currentUser = user;
    if (currentUser == null) return;

    final nameController =
        TextEditingController(text: name);

    final phoneController =
        TextEditingController(text: phone);

    final formKey = GlobalKey<FormState>();

    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
          title: Text(
            'Edit Profile',
            style: TextStyle(
              color: foreground,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (value) {
                      if (value == null ||
                          value.trim().length < 2) {
                        return 'Enter a valid name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),
                  TextFormField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: (value) {
                      final phone = value?.trim() ?? '';

                      if (!RegExp(r'^\+?[0-9]{8,15}$')
                          .hasMatch(phone)) {
                        return 'Enter a valid phone number';
                      }

                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) {
                  return;
                }

                Navigator.pop(dialogContext, {
                  'fullName': nameController.text.trim(),
                  'phone': phoneController.text.trim(),
                });
              },
              child: const Text('Save Changes'),
            ),
          ],
        );
      },
    );

    // Allow the closing dialog to finish using its controllers.
    await Future<void>.delayed(
      const Duration(milliseconds: 350),
    );

    nameController.dispose();
    phoneController.dispose();

    if (result == null || !mounted) return;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .update(result);

      _showMessage('Profile updated successfully.');
    } catch (_) {
      _showMessage('Unable to update profile.');
    }
  }

  Future<void> _resetPassword() async {
    final email = user?.email;

    if (email == null) {
      _showMessage('Email address is unavailable.');
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: surface,
          title: const Text('Reset Password'),
          content: Text(
            'Send a password reset link to $email?',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              child: const Text('Send Link'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    try {
      await FirebaseAuth.instance
          .sendPasswordResetEmail(email: email);

      _showMessage('Password reset email sent.');
    } catch (_) {
      _showMessage('Unable to send reset email.');
    }
  }

Future<void> _logout() async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: Text(
          'Sign Out',
          style: TextStyle(
            color: foreground,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Are you sure you want to sign out?',
          style: TextStyle(color: secondary),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            icon: const Icon(Icons.logout),
            label: const Text('Sign Out'),
          ),
        ],
      );
    },
  );

  if (confirmed != true || !mounted) return;

  try {
    await FirebaseAuth.instance.signOut();
  } catch (_) {
    _showMessage(
      'Unable to sign out. Please try again.',
    );
  }
}


  Widget _header() {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [blue, neon],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: blue.withValues(alpha: 0.25),
                blurRadius: 20,
              ),
            ],
          ),
          child: const Icon(
            Icons.person_outline,
            color: Colors.white,
            size: 28,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'My Profile',
                style: TextStyle(
                  color: foreground,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                ),
              ),
              Text(
                'YOUR DIGITAL GARAGE',
                style: TextStyle(
                  color: secondary,
                  fontSize: 10,
                  letterSpacing: 1.8,
                ),
              ),
            ],
          ),
        ),
        IconButton(
  tooltip: isDark
      ? 'Switch to Light Mode'
      : 'Switch to Dark Mode',
  onPressed: () {
    ChargeSpotApp.of(context).toggleTheme();
  },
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

  Widget _profileCard(String name, String email) {
    final initial = name.trim().isNotEmpty
        ? name.trim()[0].toUpperCase()
        : 'D';

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF142B52),
            Color(0xFF09162B),
            Color(0xFF07101E),
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: neon.withValues(alpha: 0.28),
        ),
        boxShadow: [
          BoxShadow(
            color: blue.withValues(alpha: 0.12),
            blurRadius: 30,
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _ProfileTechPainter(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(28),
            child: Center(
              child: Column(
                children: [
                  Container(
                    width: 110,
                    height: 110,
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: neon.withValues(alpha: 0.5),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: neon.withValues(alpha: 0.12),
                          blurRadius: 30,
                        ),
                      ],
                    ),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            Color(0xFF2452A0),
                            Color(0xFF10213E),
                          ],
                        ),
                      ),
                      child: Text(
                        initial,
                        style: const TextStyle(
                          color: neon,
                          fontSize: 42,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    email,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF91AACD),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: neon.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: neon.withValues(alpha: 0.3),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.bolt,
                          color: neon,
                          size: 17,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'EV DRIVER',
                          style: TextStyle(
                            color: neon,
                            fontSize: 11,
                            letterSpacing: 1.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 30,
        bottom: 15,
      ),
      child: Text(
        title,
        style: TextStyle(
          color: foreground,
          fontSize: 19,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
      ),
    );
  }

  Widget _menuTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: color.withValues(alpha: 0.17),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: foreground,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: secondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: secondary,
                  size: 21,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: accent, size: 22),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: secondary,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _personalInfo(
    String name,
    String email,
    String phone,
  ) {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(
          color: accent.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Account Details',
                  style: TextStyle(
                    color: foreground,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => _editProfile(name, phone),
                icon: Icon(
                  Icons.edit_outlined,
                  color: accent,
                  size: 17,
                ),
                label: Text(
                  'Edit',
                  style: TextStyle(color: accent),
                ),
              ),
            ],
          ),
          _infoRow(
            Icons.person_outline,
            'Full Name',
            name,
          ),
          Divider(
            color: secondary.withValues(alpha: 0.12),
          ),
          _infoRow(
            Icons.email_outlined,
            'Email Address',
            email,
          ),
          Divider(
            color: secondary.withValues(alpha: 0.12),
          ),
          _infoRow(
            Icons.phone_outlined,
            'Phone Number',
            phone.isEmpty ? 'Not provided' : phone,
          ),
        ],
      ),
    );
  }

  Widget _buildContent(Map<String, dynamic> data) {
    final name = data['fullName']?.toString() ?? 'Driver';

    final email =
        user?.email ?? data['email']?.toString() ?? '';

    final phone = data['phone']?.toString() ?? '';

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 850),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            22, 20, 22, 30,
          ),
          children: [
            _header(),
            const SizedBox(height: 26),
            _profileCard(name, email),

            _sectionTitle('Personal Information'),
            _personalInfo(name, email, phone),

            _sectionTitle('My Garage'),

            _menuTile(
              icon: Icons.directions_car_outlined,
              title: 'My Vehicles',
              subtitle: 'Manage your electric vehicles',
              color: accent,
              onTap: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) =>
          const DriverVehiclesScreen(),
    ),
  );
},
            ),

           _menuTile(
  icon: Icons.credit_card_outlined,
  title: 'Payment Methods',
  subtitle: 'Manage your digital wallet',
  color: isDark
      ? const Color(0xFF927BFF)
      : const Color(0xFF6941C6),
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const DriverPaymentScreen(),
      ),
    );
  },
),

            _sectionTitle('Security & Preferences'),

            _menuTile(
              icon: Icons.lock_outline,
              title: 'Password & Security',
              subtitle: 'Reset your account password',
              color: isDark
                  ? const Color(0xFF21BFA5)
                  : const Color(0xFF087F70),
              onTap: _resetPassword,
            ),

            _menuTile(
              icon: isDark
                  ? Icons.dark_mode_outlined
                  : Icons.light_mode_outlined,
              title: 'Appearance',
              subtitle: isDark
                  ? 'Dark Mode is active'
                  : 'Light Mode is active',
              color: accent,
             onTap: () {
  ChargeSpotApp.of(context).toggleTheme();
},
            ),

            const SizedBox(height: 22),

            SizedBox(
              height: 56,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: isDark
                      ? const Color(0xFFFB7185)
                      : const Color(0xFFDC2626),
                  side: BorderSide(
                    color: const Color(0xFFFB7185)
                        .withValues(alpha: 0.35),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                onPressed: _logout,
                icon: const Icon(Icons.logout_rounded),
                label: const Text(
                  'Sign Out',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

            Center(
              child: Text(
                'CHARGESPOT  •  DRIVE THE FUTURE',
                style: TextStyle(
                  color: secondary,
                  fontSize: 9,
                  letterSpacing: 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = user;

    if (currentUser == null) {
      return const Center(
        child: Text('Please sign in to continue.'),
      );
    }

    return ColoredBox(
      color: background,
      child: StreamBuilder<
          DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Unable to load your profile.'),
            );
          }

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(
                color: accent,
              ),
            );
          }

          final data = snapshot.data?.data();

          if (data == null) {
            return const Center(
              child: Text('Profile not found.'),
            );
          }

          return _buildContent(data);
        },
      ),
    );
  }
}

class _ProfileTechPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF38D9FF)
          .withValues(alpha: 0.045)
      ..strokeWidth = 1;

    for (double x = 0; x < size.width; x += 25) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint,
      );
    }

    for (double y = 0; y < size.height; y += 25) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }

    final ring = Paint()
      ..color = const Color(0xFF38D9FF)
          .withValues(alpha: 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final center = Offset(
      size.width * 0.5,
      size.height * 0.35,
    );

    for (int i = 0; i < 5; i++) {
      canvas.drawCircle(
        center,
        65 + i * 28.0,
        ring,
      );
    }
  }

  @override
  bool shouldRepaint(
    covariant _ProfileTechPainter oldDelegate,
  ) => false;
}
