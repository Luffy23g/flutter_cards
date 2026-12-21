import 'package:flutter/material.dart';
import 'dart:typed_data';


const _bg = Color(0xFFF8F5F4);

class CardOption {
  const CardOption(this.name, this.price, this.colors);
  final String name;
  final int price;
  final List<Color> colors;
}

const cardOptions = [
  CardOption('Silver', 0, [Color(0xFFE6E6E6), Color(0xFFB9B9B9)]),
  CardOption('Gold', 349, [Color(0xFFD9C48F), Color(0xFFB8A06A)]),
  CardOption('Black', 599, [Color(0xFF4A4A4A), Color(0xFF111111)]),
];

Route<T> orderRoute<T>(Widget page) => MaterialPageRoute<T>(
  settings: const RouteSettings(name: 'order'),
  builder: (_) => page,
);

String orderMoney(int v) => '\$$v.00';

const _title = TextStyle(
    fontSize: 30, fontWeight: FontWeight.w600, letterSpacing: -0.5);
const _sub = TextStyle(fontSize: 14, color: Color(0xFF8A8A8A));

class MiniCard extends StatelessWidget {
  const MiniCard(this.option, {super.key, this.compact = false});
  final CardOption option;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final dark = option.name == 'Black';
    final fg = dark ? Colors.white : Colors.black87;
    return AspectRatio(
      aspectRatio: 1.586,
      child: Container(
        padding: EdgeInsets.all(compact ? 8 : 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(compact ? 10 : 18),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: option.colors,
          ),
          boxShadow: const [
            BoxShadow(
                color: Color(0x22000000), blurRadius: 18, offset: Offset(0, 8))
          ],
        ),
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: Transform.rotate(
                angle: 1.5708,
                child: Icon(Icons.wifi, color: fg, size: compact ? 12 : 24),
              ),
            ),
            const Spacer(),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('DailyFlutterUI',
                    style: TextStyle(fontSize: compact ? 6 : 11, color: fg)),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('VISA',
                        style: TextStyle(
                            fontSize: compact ? 12 : 24,
                            fontWeight: FontWeight.w900,
                            fontStyle: FontStyle.italic,
                            height: 1,
                            color: fg)),
                    Text(option.name,
                        style: TextStyle(
                            fontSize: compact ? 5 : 9, height: 1.2, color: fg)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class BlackButton extends StatelessWidget {
  const BlackButton(this.label, this.onPressed, {super.key});
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          shape: const StadiumBorder(),
        ),
        onPressed: onPressed,
        child: Text(label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class WhiteButton extends StatelessWidget {
  const WhiteButton(this.label, this.icon, this.onPressed, {super.key});
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          shape: const StadiumBorder(),
        ),
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(label,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

// ---------- 1. Choose card ----------
class ChooseCardPage extends StatefulWidget {
  const ChooseCardPage({super.key});

  @override
  State<ChooseCardPage> createState() => _ChooseCardPageState();
}

class _ChooseCardPageState extends State<ChooseCardPage> {
  final _controller = PageController(viewportFraction: 0.86, initialPage: 1);
  int _index = 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final option = cardOptions[_index];
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                padding: EdgeInsets.zero,
                alignment: Alignment.centerLeft,
              ),
              const SizedBox(height: 12),
              const Text('Choose your card', style: _title),
              const SizedBox(height: 6),
              const Text('Pick the metal that suits you.', style: _sub),
              const SizedBox(height: 36),
              SizedBox(
                height: 210,
                child: PageView.builder(
                  controller: _controller,
                  itemCount: cardOptions.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Center(child: MiniCard(cardOptions[i])),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < cardOptions.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      height: 6,
                      width: i == _index ? 18 : 6,
                      decoration: BoxDecoration(
                        color: i == _index
                            ? Colors.black
                            : const Color(0xFFCFCFCF),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Center(
                child: Text(
                  option.price == 0
                      ? '${option.name} card · Free'
                      : '${option.name} card · ${orderMoney(option.price)} / year',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
              const Spacer(),
              BlackButton(
                'Choose ${option.name}',
                    () => Navigator.of(context)
                    .push(orderRoute(ConfirmOrderPage(option: option))),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- 2. Confirm order ----------
class ConfirmOrderPage extends StatelessWidget {
  const ConfirmOrderPage({super.key, required this.option});
  final CardOption option;

  Widget _row(String a, String b, {bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Text(a,
            style: TextStyle(
                fontSize: 14,
                color: bold ? Colors.black : const Color(0xFF8A8A8A))),
        const Spacer(),
        Text(b,
            style: TextStyle(
                fontSize: bold ? 18 : 14, fontWeight: FontWeight.w600)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                padding: EdgeInsets.zero,
                alignment: Alignment.centerLeft,
              ),
              const SizedBox(height: 12),
              const Text('Confirm order', style: _title),
              const SizedBox(height: 6),
              const Text('Review your new card before you pay.', style: _sub),
              const SizedBox(height: 28),
              Hero(tag: 'order-card', child: MiniCard(option)),
              const SizedBox(height: 24),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    _row('${option.name} metal card', orderMoney(option.price)),
                    _row('Card issuance', 'FREE'),
                    _row('Delivery · 5-7 days', 'FREE'),
                    const Divider(height: 16),
                    _row('Total', orderMoney(option.price), bold: true),
                  ],
                ),
              ),
              const Spacer(),
              BlackButton(
                'Pay ${orderMoney(option.price)}',
                    () => Navigator.of(context)
                    .push(orderRoute(OrderPlacedPage(option: option))),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- 3. Order placed ----------
// ---------- 3. Order placed ----------
class TerminalIllustration extends StatefulWidget {
  const TerminalIllustration({super.key});
  @override
  State<TerminalIllustration> createState() => _TerminalIllustrationState();
}

class _TerminalIllustrationState extends State<TerminalIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2600))
    ..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 300,
      height: 260,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => CustomPaint(painter: _PosPainter(_c.value)),
      ),
    );
  }
}

class _PosPainter extends CustomPainter {
  _PosPainter(this.t);
  final double t;

  static const double L = 170, W = 96;
  static const Offset o = Offset(30, 150);

  double seg(double a, double b, [Curve c = Curves.easeOut]) =>
      c.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

  Offset pos(double u, double v) =>
      Offset(o.dx + 0.866 * (u + v), o.dy - 0.5 * u + 0.5 * v);

  Float64List matrix(double dy) => Matrix4(
      0.866, -0.5, 0, 0, 0.866, 0.5, 0, 0, 0, 0, 1, 0, o.dx, o.dy + dy, 0, 1)
      .storage;

  @override
  void paint(Canvas canvas, Size size) {
    // ground shadow
    canvas.drawOval(
      Rect.fromCenter(center: pos(L * 0.5, W * 0.5) + const Offset(0, 26), width: 230, height: 50),
      Paint()..color = const Color(0x14000000),
    );

    // receipt paper (behind the body)
    final p = seg(0.45, 1.0);
    if (p > 0) {
      final len = 78 * p;
      final b1 = pos(L, W * 0.15), b2 = pos(L, W * 0.85);
      final t1 = b1 + Offset(16, -len), t2 = b2 + Offset(16, -len * 0.92);
      final path = Path()
        ..moveTo(b1.dx, b1.dy)
        ..lineTo(t1.dx, t1.dy)
        ..lineTo(t2.dx, t2.dy)
        ..lineTo(b2.dx, b2.dy)
        ..close();
      canvas.drawShadow(path, const Color(0x55000000), 3, false);
      canvas.drawPath(path, Paint()..color = Colors.white);
      final line = Paint()
        ..color = const Color(0xFFD5D5D5)
        ..strokeWidth = 1.5;
      for (var i = 1; i <= 3; i++) {
        final f = i * 0.22;
        final a = Offset.lerp(t1, b1, f)! + const Offset(0, 0);
        final b = Offset.lerp(t2, b2, f)!;
        canvas.drawLine(Offset.lerp(a, b, 0.15)!, Offset.lerp(a, b, 0.85)!, line);
      }
    }

    // body side (extrusion)
    final body = RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, L, W), const Radius.circular(16));
    for (var i = 15; i >= 1; i--) {
      canvas.save();
      canvas.transform(matrix(i.toDouble()));
      canvas.drawRRect(
          body,
          Paint()
            ..color = Color.lerp(const Color(0xFFE6E6E6), const Color(0xFFB9B9B9),
                i / 15)!);
      canvas.restore();
    }

    // top face
    canvas.save();
    canvas.transform(matrix(0));
    canvas.drawRRect(body, Paint()..color = const Color(0xFF1E1E1E));

    // screen
    final screen = RRect.fromRectAndRadius(
        const Rect.fromLTWH(L * 0.48, 9, L * 0.48, W - 18), const Radius.circular(7));
    canvas.drawRRect(screen, Paint()..color = Colors.white);

    // green tick
    final k = seg(0.3, 0.62, Curves.easeOutBack);
    if (k > 0) {
      canvas.save();
      canvas.translate(L * 0.72, W / 2);
      canvas.scale(k);
      final tick = Path()
        ..moveTo(-13, -1)
        ..lineTo(-4, 9)
        ..lineTo(14, -11);
      canvas.drawPath(
          tick,
          Paint()
            ..color = const Color(0xFF2DBE60)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 7
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round);
      canvas.restore();
    }

    // keypad: 4 along the length, 3 across
    for (var r = 0; r < 4; r++) {
      for (var c = 0; c < 3; c++) {
        final last = r == 0 && c == 2;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(12 + r * 19.0, 12 + c * 24.0, 15, 15),
              const Radius.circular(7.5)),
          Paint()..color = last ? const Color(0xFF2DBE60) : const Color(0xFFF2F2F2),
        );
      }
    }
    canvas.restore();

    // gold card dropping in, then fading
    final drop = seg(0.0, 0.28);
    final fade = 1 - seg(0.28, 0.46, Curves.easeIn);
    final appear = seg(0.0, 0.08);
    final a = (fade * appear).clamp(0.0, 1.0);
    if (a > 0) {
      final c = pos(L * 0.28, W * 0.5) + Offset(0, -70 * (1 - drop) - 18);
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(-0.45);
      final r = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: 74, height: 46),
          const Radius.circular(7));
      canvas.drawRRect(
          r,
          Paint()
            ..shader = const LinearGradient(
              colors: [Color(0xFFE9D9A8), Color(0xFFC9B073)],
            ).createShader(r.outerRect)
            ..color = Colors.white.withOpacity(a));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_PosPainter old) => old.t != t;
}
// ---------- 4. Receipt (placeholder, built in step 2) ----------
class ReceiptPage extends StatefulWidget {
  const ReceiptPage({super.key, required this.option});
  final CardOption option;
  @override
  State<ReceiptPage> createState() => _ReceiptPageState();
}

class _ReceiptPageState extends State<ReceiptPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2800))
    ..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _row(String a, String b, {bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(a,
            style: TextStyle(
                fontSize: 10,
                letterSpacing: 0.6,
                color: bold ? Colors.black : Colors.black54,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w400)),
        Text(b,
            style: TextStyle(
                fontSize: 10,
                letterSpacing: 0.6,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w500)),
      ],
    ),
  );

  Widget _dash() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: LayoutBuilder(
      builder: (_, c) => Row(
        children: List.generate(
          (c.maxWidth / 6).floor(),
              (i) => Expanded(
            child: Container(
                height: 1,
                color: i.isEven ? Colors.black26 : Colors.transparent),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final o = widget.option;
    final d = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    final no = 'SL-${two(d.year % 100)}${two(d.month)}${two(d.day)}-0604';
    final date = '${two(d.day)}/${two(d.month)}/${d.year}';

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text('Receipt',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // printer slot
            Container(
              width: 300,
              height: 14,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(7),
                gradient: const LinearGradient(
                    colors: [Color(0xFF3A3A3A), Color(0xFF111111)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter),
              ),
              child: const Align(
                alignment: Alignment(0.85, 0),
                child: CircleAvatar(
                    radius: 3, backgroundColor: Color(0xFF2DBE60)),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (_, child) => ClipRect(
                    child: Align(
                      alignment: Alignment.topCenter,
                      heightFactor:
                      Curves.easeInOut.transform(_c.value).clamp(0.02, 1.0),
                      child: child,
                    ),
                  ),
                  child: Container(
                    width: 256,
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
                    color: Colors.white,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Center(
                          child: Text('SLATE',
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 4)),
                        ),
                        const SizedBox(height: 4),
                        const Center(
                          child: Text('CARD ORDER RECEIPT',
                              style: TextStyle(
                                  fontSize: 9,
                                  letterSpacing: 1.5,
                                  color: Colors.black54)),
                        ),
                        _dash(),
                        _row('RECEIPT', no),
                        _row('DATE', date),
                        _row('CARDHOLDER', 'DAILYFLUTTERUI'),
                        _dash(),
                        _row('${o.name.toUpperCase()} METAL CARD',
                            orderMoney(o.price)),
                        const Text('Annual fee · billed yearly',
                            style:
                            TextStyle(fontSize: 9, color: Colors.black45)),
                        _row('CARD ISSUANCE', 'FREE'),
                        _row('DELIVERY · 5-7 DAYS', 'FREE'),
                        _dash(),
                        _row('TOTAL', orderMoney(o.price), bold: true),
                        _dash(),
                        _row('PAID BY', 'VISA'),
                        _row('STATUS', 'APPROVED'),
                        const SizedBox(height: 14),
                        SizedBox(
                          height: 46,
                          child: CustomPaint(painter: _BarcodePainter()),
                        ),
                        const SizedBox(height: 6),
                        Center(
                          child: Text(no,
                              style: const TextStyle(
                                  fontSize: 9, letterSpacing: 1.5)),
                        ),
                        const SizedBox(height: 14),
                        const Center(
                          child: Text('Thank you for choosing Slate.',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontStyle: FontStyle.italic,
                                  fontFamily: 'serif')),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            AnimatedBuilder(
              animation: _c,
              builder: (_, __) => Padding(
                padding: const EdgeInsets.only(bottom: 18, top: 8),
                child: Text(
                  _c.value < 1 ? 'Printing your receipt…' : 'Receipt ready',
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarcodePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.black;
    var x = 0.0;
    var i = 0;
    while (x < size.width) {
      final w = (i * 7 % 4 + 1) * 1.2;
      if (i.isEven) canvas.drawRect(Rect.fromLTWH(x, 0, w, size.height), p);
      x += w + 1;
      i++;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Receipt'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text('Receipt coming in step 2',
            style: TextStyle(color: Colors.white)),
      ),
    );
  }

class OrderPlacedPage extends StatelessWidget {
  const OrderPlacedPage({super.key, required this.option});
  final CardOption option;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 40),
                      const TerminalIllustration(),
                      const SizedBox(height: 8),
                      const Text('Order placed',
                          style: TextStyle(
                              fontSize: 26, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Text(
                        'Your ${option.name} card is on its way.\nWe\'ll let you know the moment it ships.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Colors.black45, height: 1.4),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Paid',
                                    style: TextStyle(color: Colors.black45)),
                                Text(orderMoney(option.price),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                            const Divider(height: 24),
                            const Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Arrives',
                                    style: TextStyle(color: Colors.black45)),
                                Text('5-7 business days',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(27)),
                  ),
                  onPressed: () => Navigator.of(context)
                      .push(orderRoute(ReceiptPage(option: option))),
                  child: const Text('View receipt'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(27)),
                  ),
                  onPressed: () => Navigator.of(context)
                      .popUntil((r) => r.settings.name != 'order'),
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}