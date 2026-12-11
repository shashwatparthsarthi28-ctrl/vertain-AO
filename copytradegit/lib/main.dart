import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ============================================================ THEME / COLORS

class C {
  static const bg = Color(0xFF050810);
  static const panel = Color(0xFF0B1220);
  static const field = Color(0xFF080E1B);
  static const cyan = Color(0xFF00E5FF);
  static const violet = Color(0xFF7C4DFF);
  static const green = Color(0xFF00E676);
  static const red = Color(0xFFFF4D6D);
  static const text = Color(0xFFE6F1FF);
  static const dim = Color(0xFF7B8BA5);
  static const line = Color(0xFF1B2A44);
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: C.bg,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(const AutomateApp());
}

class AutomateApp extends StatelessWidget {
  const AutomateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Automate',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: C.bg,
        colorScheme: const ColorScheme.dark(
          primary: C.cyan,
          secondary: C.violet,
          surface: C.panel,
        ),
      ),
      home: const LoginPage(),
    );
  }
}

// ============================================================ BACKGROUND

class GridPainter extends CustomPainter {
  final double t;
  const GridPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0, -0.9),
          radius: 1.3,
          colors: [Color(0xFF0F1D38), C.bg],
        ).createShader(rect),
    );

    final grid = Paint()
      ..color = const Color(0x10FFFFFF)
      ..strokeWidth = 1;
    for (double x = 0; x <= size.width; x += 36) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = 0; y <= size.height; y += 36) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final sy = size.height * t;
    final band = Rect.fromLTWH(0, sy - 50, size.width, 100);
    canvas.drawRect(
      band,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x0000E5FF), Color(0x2200E5FF), Color(0x0000E5FF)],
        ).createShader(band),
    );
  }

  @override
  bool shouldRepaint(GridPainter old) => old.t != t;
}

class SciBackground extends StatefulWidget {
  final Widget child;
  const SciBackground({super.key, required this.child});

  @override
  State<SciBackground> createState() => _SciBackgroundState();
}

class _SciBackgroundState extends State<SciBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 8))
        ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) => CustomPaint(painter: GridPainter(_c.value)),
            ),
          ),
        ),
        SafeArea(child: widget.child),
      ],
    );
  }
}

// ============================================================ SHARED WIDGETS

class Panel extends StatelessWidget {
  final Widget child;
  final Color border;
  final EdgeInsets padding;
  const Panel({
    super.key,
    required this.child,
    this.border = C.cyan,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: C.panel.withAlpha(220),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border.withAlpha(90)),
        boxShadow: [BoxShadow(color: border.withAlpha(28), blurRadius: 20)],
      ),
      child: child,
    );
  }
}

class Caption extends StatelessWidget {
  final String text;
  final Color color;
  const Caption(this.text, {super.key, this.color = C.dim});

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        color: color,
        fontSize: 11,
        letterSpacing: 1.6,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class PulseDot extends StatefulWidget {
  final Color color;
  const PulseDot({super.key, this.color = C.green});

  @override
  State<PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1100))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Container(
        width: 9,
        height: 9,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.color,
          boxShadow: [
            BoxShadow(
              color: widget.color.withAlpha((60 + 150 * _c.value).round()),
              blurRadius: 4 + 8 * _c.value,
              spreadRadius: 1 + 2 * _c.value,
            ),
          ],
        ),
      ),
    );
  }
}

class SciField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final IconData icon;
  final bool obscure;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final TextInputAction? action;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  const SciField({
    super.key,
    required this.label,
    required this.controller,
    required this.icon,
    this.obscure = false,
    this.suffix,
    this.keyboardType,
    this.action,
    this.onChanged,
    this.onSubmitted,
  });

  OutlineInputBorder _b(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: c, width: w),
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Caption(label),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          textInputAction: action,
          autocorrect: false,
          enableSuggestions: false,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          cursorColor: C.cyan,
          style: const TextStyle(color: C.text, fontSize: 15),
          decoration: InputDecoration(
            filled: true,
            fillColor: C.field,
            isDense: true,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
            prefixIcon: Icon(icon, size: 20, color: C.cyan),
            suffixIcon: suffix,
            border: _b(C.line),
            enabledBorder: _b(C.line),
            focusedBorder: _b(C.cyan, 1.5),
          ),
        ),
      ],
    );
  }
}

class NeonButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool loading;
  final List<Color> colors;
  const NeonButton({
    super.key,
    required this.label,
    required this.onTap,
    this.loading = false,
    this.colors = const [C.cyan, C.violet],
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [BoxShadow(color: colors.first.withAlpha(60), blurRadius: 18)],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(colors: colors),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: loading ? null : onTap,
            child: SizedBox(
              height: 50,
              child: Center(
                child: loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.5, color: Colors.white),
                      )
                    : Text(
                        label.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SciSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  const SciSwitch({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    return GestureDetector(
      onTap: enabled ? () => onChanged!(!value) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        width: 52,
        height: 28,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: value ? C.cyan.withAlpha(50) : C.field,
          border: Border.all(color: value ? C.cyan : C.line, width: 1.3),
          boxShadow: value
              ? [BoxShadow(color: C.cyan.withAlpha(60), blurRadius: 10)]
              : const [],
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 220),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: value ? C.cyan : C.dim,
            ),
          ),
        ),
      ),
    );
  }
}

class Logo extends StatelessWidget {
  final double size;
  const Logo({super.key, this.size = 56});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(colors: [C.cyan, C.violet]),
        boxShadow: [BoxShadow(color: C.cyan.withAlpha(70), blurRadius: 22)],
      ),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Container(
          decoration: const BoxDecoration(shape: BoxShape.circle, color: C.bg),
          child: Icon(Icons.hub_outlined, color: C.cyan, size: size * 0.5),
        ),
      ),
    );
  }
}

Route<T> fadeRoute<T>(Widget page) => PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 450),
      pageBuilder: (context, a, b) => page,
      transitionsBuilder: (context, a, b, child) =>
          FadeTransition(opacity: a, child: child),
    );

// ============================================================ LOGIN

class Broker {
  final String name;
  final Color color;
  const Broker(this.name, this.color);
}

const brokers = [
  Broker('IQOption', Color(0xFFF59E0B)),
  Broker('Quotex', Color(0xFF29B6F6)),
  Broker('Binary/Deriv', Color(0xFFFF4D6D)),
  Broker('Alpari', Color(0xFF00E676)),
  Broker('GCOption', Color(0xFFB388FF)),
  Broker('PocketOption', Color(0xFF40C4FF)),
  Broker('Bitness', Color(0xFFFF6E40)),
  Broker('MangoTrade', Color(0xFFFFD740)),
];

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  int mode = 0;
  int broker = 0;
  bool obscure = true;
  bool savePw = true;
  bool loading = false;
  String? error;
  final email = TextEditingController();
  final pass = TextEditingController();

  @override
  void dispose() {
    email.dispose();
    pass.dispose();
    super.dispose();
  }

  Future<void> login() async {
    FocusScope.of(context).unfocus();
    final e = email.text.trim();
    if (!e.contains('@') || !e.contains('.')) {
      setState(() => error = 'Enter a valid account e-mail.');
      return;
    }
    if (pass.text.isEmpty) {
      setState(() => error = 'Enter your password.');
      return;
    }
    setState(() {
      error = null;
      loading = true;
    });
    await Future.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(fadeRoute(DashboardPage(
      email: e,
      broker: brokers[broker].name,
      mode: mode == 0 ? 'Binary Options' : 'Forex Options',
    )));
  }

  Widget _modeTab(int i, String label, IconData icon) {
    final sel = mode == i;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => mode = i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            gradient: sel
                ? LinearGradient(
                    colors: [C.cyan.withAlpha(60), C.violet.withAlpha(60)])
                : null,
            border: Border.all(color: sel ? C.cyan : Colors.transparent),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: sel ? C.cyan : C.dim),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: sel ? C.text : C.dim,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _brokerChip(int i) {
    final b = brokers[i];
    final sel = broker == i;
    return GestureDetector(
      onTap: () => setState(() => broker = i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: sel ? C.cyan.withAlpha(30) : C.field,
          border: Border.all(color: sel ? C.cyan : C.line),
        ),
        child: Row(
          children: [
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(shape: BoxShape.circle, color: b.color),
            ),
            const SizedBox(width: 8),
            Text(
              b.name,
              style: TextStyle(
                fontSize: 13,
                color: sel ? C.text : C.dim,
                fontWeight: sel ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SciBackground(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: Logo()),
                  const SizedBox(height: 14),
                  const Center(
                    child: Text(
                      'AUTOMATE',
                      style: TextStyle(
                        color: C.text,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 8,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Center(child: Caption('Automated trading console')),
                  const SizedBox(height: 24),
                  Panel(
                    padding: const EdgeInsets.all(4),
                    child: Row(children: [
                      _modeTab(0, 'Binary Options', Icons.swap_vert),
                      const SizedBox(width: 4),
                      _modeTab(1, 'Forex Options', Icons.show_chart),
                    ]),
                  ),
                  const SizedBox(height: 14),
                  Panel(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Select the broker. Enter your trading account login details for authorization.',
                          style: TextStyle(
                              color: C.dim, fontSize: 12.5, height: 1.4),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          height: 42,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: brokers.length,
                            separatorBuilder: (context, i) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, i) => _brokerChip(i),
                          ),
                        ),
                        const SizedBox(height: 20),
                        SciField(
                          label: 'Account E-mail',
                          controller: email,
                          icon: Icons.alternate_email,
                          keyboardType: TextInputType.emailAddress,
                          action: TextInputAction.next,
                          onChanged: (_) {
                            if (error != null) setState(() => error = null);
                          },
                        ),
                        const SizedBox(height: 16),
                        SciField(
                          label: 'Password',
                          controller: pass,
                          icon: Icons.lock_outline,
                          obscure: obscure,
                          action: TextInputAction.done,
                          onChanged: (_) {
                            if (error != null) setState(() => error = null);
                          },
                          onSubmitted: (_) => login(),
                          suffix: IconButton(
                            icon: Icon(
                              obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 20,
                              color: C.dim,
                            ),
                            onPressed: () =>
                                setState(() => obscure = !obscure),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => setState(() => savePw = !savePw),
                              child: Row(children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 150),
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(5),
                                    color: savePw
                                        ? C.cyan.withAlpha(40)
                                        : Colors.transparent,
                                    border: Border.all(
                                        color: savePw ? C.cyan : C.dim),
                                  ),
                                  child: savePw
                                      ? const Icon(Icons.check,
                                          size: 14, color: C.cyan)
                                      : null,
                                ),
                                const SizedBox(width: 8),
                                const Text('Save Password',
                                    style: TextStyle(
                                        color: C.dim, fontSize: 13)),
                              ]),
                            ),
                          ],
                        ),
                        if (error != null) ...[
                          const SizedBox(height: 12),
                          Row(children: [
                            const Icon(Icons.error_outline,
                                size: 16, color: C.red),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(error!,
                                  style: const TextStyle(
                                      color: C.red, fontSize: 12.5)),
                            ),
                          ]),
                        ],
                        const SizedBox(height: 20),
                        NeonButton(
                            label: 'Login', onTap: login, loading: loading),
                        const SizedBox(height: 16),
                        Center(
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            children: const [
                              Text("Don't have an account yet? ",
                                  style:
                                      TextStyle(color: C.dim, fontSize: 13)),
                              Text('Start Now',
                                  style: TextStyle(
                                    color: C.cyan,
                                    fontSize: 13,
                                    decoration: TextDecoration.underline,
                                    decorationColor: C.cyan,
                                  )),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Center(
                    child: Text(
                      'Developed by harddeveloper16',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: C.dim, fontSize: 11),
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
}

// ============================================================ DASHBOARD

enum CopyState { idle, connecting, failed }

class DashboardPage extends StatefulWidget {
  final String email, broker, mode;
  const DashboardPage({
    super.key,
    required this.email,
    required this.broker,
    required this.mode,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late String apiKey = _makeKey();
  bool copyOn = false;
  CopyState state = CopyState.idle;
  int _run = 0;

  static String _makeKey() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final r = Random.secure();
    String part() =>
        List.generate(8, (_) => chars[r.nextInt(chars.length)]).join();
    return 'AK-${part()}-${part()}-${part()}-${part()}';
  }

  Future<void> _connect() async {
    final id = ++_run;
    setState(() {
      copyOn = true;
      state = CopyState.connecting;
    });
    await Future.delayed(const Duration(milliseconds: 2600));
    if (!mounted || id != _run) return;
    setState(() => state = CopyState.failed);
  }

  void _toggle(bool v) {
    if (v) {
      _connect();
    } else {
      _run++;
      setState(() {
        copyOn = false;
        state = CopyState.idle;
      });
    }
  }

  Future<void> _copyKey() async {
    await Clipboard.setData(ClipboardData(text: apiKey));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('API key copied'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  Widget _chip(String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: color.withAlpha(28),
          border: Border.all(color: color.withAlpha(120)),
        ),
        child: Text(text,
            style: TextStyle(
                color: color, fontSize: 11.5, fontWeight: FontWeight.w600)),
      );

  Widget _copyBody() {
    switch (state) {
      case CopyState.idle:
        return const Text(
          'Enable to start mirroring trades from a master account.',
          style: TextStyle(color: C.dim, fontSize: 13, height: 1.4),
        );
      case CopyState.connecting:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Establishing secure link…',
                style: TextStyle(color: C.cyan, fontSize: 13)),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: const LinearProgressIndicator(
                minHeight: 4,
                color: C.cyan,
                backgroundColor: C.line,
              ),
            ),
          ],
        );
      case CopyState.failed:
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: C.red.withAlpha(22),
            border: Border.all(color: C.red.withAlpha(120)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(children: [
                Icon(Icons.link_off, color: C.red, size: 20),
                SizedBox(width: 8),
                Text('Could not connect',
                    style: TextStyle(
                        color: C.red,
                        fontSize: 16,
                        fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 8),
              const Text(
                "Cannot connect because this API doesn't have the capacity to support it.",
                style: TextStyle(color: C.text, fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _connect,
                  icon: const Icon(Icons.refresh, size: 18, color: C.cyan),
                  label: const Text('RETRY',
                      style: TextStyle(color: C.cyan, letterSpacing: 1.5)),
                ),
              ),
            ],
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SciBackground(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 8, 4),
              child: Row(
                children: [
                  const Logo(size: 36),
                  const SizedBox(width: 12),
                  const Text('AUTOMATE',
                      style: TextStyle(
                          color: C.text,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 4,
                          fontSize: 16)),
                  const Spacer(),
                  const PulseDot(),
                  const SizedBox(width: 8),
                  const Text('ONLINE',
                      style: TextStyle(
                          color: C.green,
                          fontSize: 11,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w700)),
                  IconButton(
                    tooltip: 'Logout',
                    icon: const Icon(Icons.logout, color: C.dim, size: 22),
                    onPressed: () => Navigator.of(context)
                        .pushReplacement(fadeRoute(const LoginPage())),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    children: [
                      Panel(
                        child: Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: C.cyan.withAlpha(25),
                                border: Border.all(color: C.cyan.withAlpha(140)),
                              ),
                              child: const Icon(Icons.person_outline,
                                  color: C.cyan),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Caption('Account'),
                                  const SizedBox(height: 4),
                                  Text(widget.email,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          color: C.text,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 8),
                                  Wrap(spacing: 8, runSpacing: 6, children: [
                                    _chip(widget.broker, C.cyan),
                                    _chip(widget.mode, C.violet),
                                  ]),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Panel(
                        border: C.violet,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              const Icon(Icons.vpn_key_outlined,
                                  size: 18, color: C.violet),
                              const SizedBox(width: 8),
                              const Caption('API key'),
                              const Spacer(),
                              IconButton(
                                tooltip: 'Regenerate',
                                visualDensity: VisualDensity.compact,
                                icon: const Icon(Icons.refresh,
                                    size: 20, color: C.dim),
                                onPressed: () =>
                                    setState(() => apiKey = _makeKey()),
                              ),
                              IconButton(
                                tooltip: 'Copy',
                                visualDensity: VisualDensity.compact,
                                icon: const Icon(Icons.copy,
                                    size: 18, color: C.dim),
                                onPressed: _copyKey,
                              ),
                            ]),
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: C.field,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: C.line),
                              ),
                              child: SelectableText(
                                apiKey,
                                style: const TextStyle(
                                  color: C.cyan,
                                  fontFamily: 'monospace',
                                  fontSize: 14,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Panel(
                        border: state == CopyState.failed ? C.red : C.cyan,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              const Icon(Icons.copy_all_outlined,
                                  size: 20, color: C.cyan),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Text('Copy Trading',
                                    style: TextStyle(
                                        color: C.text,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700)),
                              ),
                              SciSwitch(
                                value: copyOn,
                                onChanged: state == CopyState.connecting
                                    ? null
                                    : _toggle,
                              ),
                            ]),
                            const SizedBox(height: 14),
                            AnimatedSize(
                              duration: const Duration(milliseconds: 250),
                              alignment: Alignment.topCenter,
                              child: _copyBody(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
