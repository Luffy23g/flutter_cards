import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'cards_model.dart';
import 'transfers_page.dart';
import 'order_flow.dart';

void main() => runApp(const WalletApp());

class WalletApp extends StatelessWidget {
  const WalletApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.black),
    home: const Shell(),
  );
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 2;
  final model = CardsModel();

  @override
  void dispose() {
    model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _Soon('Home'),
      const TransfersPage(),
      CardsPage(model: model),
      const _Soon('Profile'),
    ];
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(children: [
        Positioned.fill(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: KeyedSubtree(key: ValueKey(tab), child: pages[tab]),
          ),
        ),
        Positioned(
          left: 32,
          right: 32,
          bottom: 16 + MediaQuery.of(context).padding.bottom,
          child: _NavBar(index: tab, onTap: (i) => setState(() => tab = i)),
        ),
      ]),
    );
  }
}

class _Soon extends StatelessWidget {
  final String name;
  const _Soon(this.name);
  @override
  Widget build(BuildContext context) => Center(
    child: Text('$name — coming next',
        style: const TextStyle(color: Colors.white54)),
  );
}

class _NavBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  const _NavBar({required this.index, required this.onTap});
  static const icons = [
    Icons.home_outlined,
    Icons.swap_horiz,
    Icons.credit_card,
    Icons.person_outline,
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(32),
        boxShadow: const [
          BoxShadow(color: Color(0x55000000), blurRadius: 16, offset: Offset(0, 6)),
        ],
      ),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
        for (var i = 0; i < icons.length; i++)
          GestureDetector(
            onTap: () => onTap(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i == index ? Colors.white : Colors.transparent,
              ),
              child: Icon(icons[i],
                  color: i == index ? Colors.black : Colors.white70),
            ),
          ),
      ]),
    );
  }
}

// ───────────────────────── Cards page ─────────────────────────

const _settingMeta = [
  ('Contactless payments', 'Tap to pay at terminals', Icons.contactless_outlined),
  ('Online purchases', 'Shops, apps and subscriptions', Icons.language),
  ('ATM withdrawals', 'Cash at any machine', Icons.atm_outlined),
  ('Spending abroad', 'Payments outside your country', Icons.public),
];

class CardsPage extends StatefulWidget {
  final CardsModel model;
  const CardsPage({super.key, required this.model});
  @override
  State<CardsPage> createState() => _CardsPageState();
}

class _CardsPageState extends State<CardsPage> {
  final controller = PageController(viewportFraction: 0.84);
  CardsModel get model => widget.model;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: model,
      builder: (context, _) {
        final c = model.card;
        final pill = model.toast ?? (model.isFrozen ? 'Card frozen' : null);
        return ListView(padding: EdgeInsets.zero, children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
              child: Row(children: [
                const Expanded(
                  child: Text('Cards',
                      style: TextStyle(
                          color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700)),
                ),
               GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () =>
                      Navigator.of(context).push(orderRoute(const ChooseCardPage())),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white24),
                    ),
                    child: const Icon(Icons.add, color: Colors.white, size: 18),
                  ),
                ),
              ]),
            ),
          ),
          SizedBox(
            height: 210,
            child: PageView.builder(
              controller: controller,
              itemCount: model.cards.length,
              onPageChanged: model.select,
              itemBuilder: (_, i) => AnimatedBuilder(
                animation: controller,
                builder: (context, child) {
                  double page = model.selected.toDouble();
                  if (controller.hasClients && controller.position.haveDimensions) {
                    page = controller.page ?? page;
                  }
                  final scale = (1 - (page - i).abs() * 0.1).clamp(0.86, 1.0);
                  return Transform.scale(scale: scale, child: child);
                },
                child: _FlipCard(
                  card: model.cards[i],
                  frozen: model.isFrozenAt(i),
                  showBack: model.detailsShown && i == model.selected,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 14, 28, 22),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${c.name} card',
                      style: const TextStyle(
                          color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(
                    '${c.kind} · •••• ${c.last4}${model.isFrozen ? ' · Frozen' : ''}',
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ]),
              ),
              for (var i = 0; i < model.cards.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.only(left: 4),
                  width: i == model.selected ? 14 : 5,
                  height: 3,
                  decoration: BoxDecoration(
                    color: i == model.selected ? Colors.white : Colors.white38,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
            ]),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 130),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: _Action(
                    icon: Icons.lock_outline,
                    label: model.isFrozen ? 'Unfreeze' : 'Freeze',
                    active: model.isFrozen,
                    onTap: model.toggleFreeze,
                  ),
                ),
                Expanded(
                  child: _Action(
                    icon: model.detailsShown
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    label: model.detailsShown ? 'Hide' : 'Details',
                    onTap: model.toggleDetails,
                  ),
                ),
                Expanded(
                  child: _Action(
                    icon: Icons.tune,
                    label: 'Limit',
                    onTap: () => _showLimit(context),
                  ),
                ),
                Expanded(
                  child: _Action(
                    icon: Icons.dialpad,
                    label: 'PIN',
                    onTap: () => _showPin(context),
                  ),
                ),
              ]),
              const SizedBox(height: 22),
              _summary(c, pill),
              const SizedBox(height: 22),
              const Text('Card settings',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(
                model.isFrozen
                    ? 'Unfreeze the card to change these'
                    : 'Choose how this card can be used',
                style: const TextStyle(color: Colors.black45, fontSize: 12),
              ),
              const SizedBox(height: 8),
              for (final (title, sub, icon) in _settingMeta)
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 250),
                  opacity: model.isFrozen ? 0.45 : 1,
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(icon, color: Colors.black54),
                    title: Text(title,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    subtitle: Text(sub, style: const TextStyle(fontSize: 11)),
                    trailing: Switch(
                      value: model.settings[title]!,
                      activeTrackColor: Colors.black,
                      onChanged: model.isFrozen ? null : (v) => model.setSetting(title, v),
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Center(
                child: TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.warning_amber_rounded, color: Color(0xFFD92D20), size: 18),
                  label: const Text('Report lost or stolen',
                      style: TextStyle(color: Color(0xFFD92D20))),
                ),
              ),
            ]),
          ),
        ]);
      },
    );
  }

  Widget _summary(BankCard c, String? pill) {
    final total = c.spending.fold<double>(0, (a, s) => a + s.amount);
    const shades = [Colors.black, Color(0xFF555555), Color(0xFF999999), Color(0xFFCCCCCC)];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x1F000000)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: const [
          Expanded(
              child: Text('Spent this month',
                  style: TextStyle(color: Colors.black45, fontSize: 11))),
          Text('Limit', style: TextStyle(color: Colors.black45, fontSize: 11)),
        ]),
        const SizedBox(height: 2),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child: Text(money(c.spent, cents: true),
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
          ),
          Text(money(c.limit),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ]),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: (c.spent / c.limit).clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 500),
            builder: (_, v, __) => LinearProgressIndicator(
              value: v,
              minHeight: 5,
              backgroundColor: const Color(0x14000000),
              color: Colors.black,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text('${money(c.remaining, cents: true)} left · resets in 22 days',
            style: const TextStyle(color: Colors.black45, fontSize: 11)),
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: pill == null
                ? const SizedBox(width: double.infinity)
                : Container(
              key: ValueKey(pill),
              width: double.infinity,
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(model.toast != null ? Icons.check_circle_outline : Icons.lock_outline,
                    color: Colors.white, size: 16),
                const SizedBox(width: 8),
                Text(pill, style: const TextStyle(color: Colors.white, fontSize: 13)),
              ]),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(children: [
          for (var i = 0; i < c.spending.length; i++)
            Expanded(
              flex: (c.spending[i].amount * 100).round(),
              child: Container(
                height: 4,
                margin: EdgeInsets.only(right: i == c.spending.length - 1 ? 0 : 3),
                decoration: BoxDecoration(
                  color: shades[i],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
        ]),
        const SizedBox(height: 10),
        for (var i = 0; i < c.spending.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(children: [
              Icon(c.spending[i].icon, size: 18, color: Colors.black54),
              const SizedBox(width: 10),
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(color: shades[i], shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(c.spending[i].name, style: const TextStyle(fontSize: 13))),
              Text(money(c.spending[i].amount, cents: true),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              SizedBox(
                width: 44,
                child: Text(
                  '${(c.spending[i].amount / total * 100).round()}%',
                  textAlign: TextAlign.right,
                  style: const TextStyle(color: Colors.black45, fontSize: 11),
                ),
              ),
            ]),
          ),
      ]),
    );
  }

  void _showLimit(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => _LimitSheet(model: model),
    );
  }

  void _showPin(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => _PinSheet(card: model.card),
    );
  }
}

class _Action extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _Action({required this.icon, required this.label, required this.onTap, this.active = false});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? Colors.black : Colors.white,
            border: Border.all(color: active ? Colors.black : const Color(0x1F000000)),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Icon(icon,
                key: ValueKey(icon),
                color: active ? Colors.white : Colors.black87),
          ),
        ),
      ),
      const SizedBox(height: 6),
      Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
    ]);
  }
}

// ───────────────────────── Sheets ─────────────────────────

Widget _handle() => Center(
  child: Container(
    width: 36,
    height: 4,
    decoration: BoxDecoration(
      color: const Color(0x22000000),
      borderRadius: BorderRadius.circular(2),
    ),
  ),
);

class _LimitSheet extends StatefulWidget {
  final CardsModel model;
  const _LimitSheet({required this.model});
  @override
  State<_LimitSheet> createState() => _LimitSheetState();
}

class _LimitSheetState extends State<_LimitSheet> {
  late double value = widget.model.card.limit.clamp(500, 15000).toDouble();

  @override
  Widget build(BuildContext context) {
    final c = widget.model.card;
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 12, 24, 24 + MediaQuery.of(context).padding.bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        _handle(),
        const SizedBox(height: 18),
        const Text('Monthly limit',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text('${c.name} card · ${money(c.spent, cents: true)} spent so far',
            style: const TextStyle(color: Colors.black45, fontSize: 12)),
        const SizedBox(height: 16),
        Center(
          child: Text(money(value),
              style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w700)),
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: Colors.black,
            inactiveTrackColor: const Color(0x22000000),
            thumbColor: Colors.black,
            overlayColor: const Color(0x1F000000),
            trackHeight: 3,
          ),
          child: Slider(
            value: value,
            min: 500,
            max: 15000,
            onChanged: (v) => setState(() => value = v.roundToDouble()),
          ),
        ),
        const SizedBox(height: 4),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          for (final a in const [1000, 2500, 5000, 10000])
            GestureDetector(
              onTap: () => setState(() => value = a.toDouble()),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: value == a ? Colors.black : const Color(0x0F000000),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(money(a),
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: value == a ? Colors.white : Colors.black87)),
              ),
            ),
        ]),
        const SizedBox(height: 22),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
            ),
            onPressed: () {
              widget.model.setLimit(value);
              Navigator.pop(context);
            },
            child: const Text('Save limit'),
          ),
        ),
      ]),
    );
  }
}

class _PinSheet extends StatefulWidget {
  final BankCard card;
  const _PinSheet({required this.card});
  @override
  State<_PinSheet> createState() => _PinSheetState();
}

class _PinSheetState extends State<_PinSheet> {
  bool reveal = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 12, 24, 24 + MediaQuery.of(context).padding.bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        _handle(),
        const SizedBox(height: 18),
        const Text('Card PIN', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        const Text(
          'Hold the button to see it. Nobody from DailyFlutterUI will ever ask you for it.',
          style: TextStyle(color: Colors.black45, fontSize: 12),
        ),
        const SizedBox(height: 24),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (final d in widget.card.pin.split(''))
            Container(
              width: 56,
              height: 60,
              margin: const EdgeInsets.symmetric(horizontal: 6),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0x0F000000),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(reveal ? d : '•',
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
            ),
        ]),
        const SizedBox(height: 24),
        Listener(
          onPointerDown: (_) => setState(() => reveal = true),
          onPointerUp: (_) => setState(() => reveal = false),
          onPointerCancel: (_) => setState(() => reveal = false),
          child: Container(
            height: 52,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(26),
            ),
            child: Center(
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(reveal ? Icons.visibility_off_outlined : Icons.fingerprint,
                    color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Text(reveal ? 'Release to hide' : 'Hold to reveal',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

// ───────────────────────── Card faces ─────────────────────────

class _FlipCard extends StatelessWidget {
  final BankCard card;
  final bool frozen, showBack;
  const _FlipCard({required this.card, required this.frozen, required this.showBack});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: showBack ? 1 : 0),
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeInOut,
        builder: (_, v, __) {
          final back = v > 0.5;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..rotateY(v * pi),
            child: back
                ? Transform(
              alignment: Alignment.center,
              transform: Matrix4.rotationY(pi),
              child: _CardBack(card: card),
            )
                : _CardFront(card: card, frozen: frozen),
          );
        },
      ),
    );
  }
}

BoxDecoration _cardBox(BankCard c) => BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: c.colors,
  ),
);

Widget _cardShell(Widget child) => DecoratedBox(
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(20),
    boxShadow: const [
      BoxShadow(color: Color(0x66000000), blurRadius: 18, offset: Offset(0, 8)),
    ],
  ),
  child: ClipRRect(borderRadius: BorderRadius.circular(20), child: child),
);

class _CardFront extends StatelessWidget {
  final BankCard card;
  final bool frozen;
  const _CardFront({required this.card, required this.frozen});

  @override
  Widget build(BuildContext context) {
    const ink = Color(0x99000000);
    return _cardShell(Stack(fit: StackFit.expand, children: [
      DecoratedBox(decoration: _cardBox(card)),
      Padding(
        padding: const EdgeInsets.all(18),
        child: Stack(children: [
          Positioned(
            top: 0,
            left: 0,
            child: Text(card.label,
                style: const TextStyle(fontSize: 10, letterSpacing: 1.4, color: ink)),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: Transform.rotate(
                angle: pi / 2, child: const Icon(Icons.wifi, color: ink, size: 22)),
          ),
          const Positioned(
            bottom: 0,
            left: 0,
            child: Text('DailyFlutterUI',
                style: TextStyle(fontSize: 11, color: ink)),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              const Text('VISA',
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                      color: Color(0xFF3A3A3D))),
              Text(card.tier, style: const TextStyle(fontSize: 9, color: ink)),
            ]),
          ),
        ]),
      ),
      IgnorePointer(
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 450),
          opacity: frozen ? 1 : 0,
          child: Stack(fit: StackFit.expand, children: [
            const ColoredBox(color: Color(0x66000000)),
            CustomPaint(painter: _SnowPainter()),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xAA000000),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: const [
                  Icon(Icons.lock_outline, color: Colors.white, size: 13),
                  SizedBox(width: 6),
                  Text('Frozen', style: TextStyle(color: Colors.white, fontSize: 12)),
                ]),
              ),
            ),
          ]),
        ),
      ),
    ]));
  }
}

class _CardBack extends StatelessWidget {
  final BankCard card;
  const _CardBack({required this.card});

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xAA000000);
    return _cardShell(Stack(fit: StackFit.expand, children: [
      DecoratedBox(decoration: _cardBox(card)),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 22),
        Container(height: 44, color: const Color(0xFF2A2A2C)),
        const Spacer(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(children: [
            Expanded(
              child: Text(card.number,
                  style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                      color: Color(0xFF2A2A2C))),
            ),
            GestureDetector(
              onTap: () {
                Clipboard.setData(ClipboardData(text: card.number));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Card number copied')),
                );
              },
              child: Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(
                    color: Color(0x33000000), shape: BoxShape.circle),
                child: const Icon(Icons.copy, size: 14, color: Color(0xFF2A2A2C)),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
          child: Row(children: [
            _kv('VALID THRU', card.expiry, ink),
            const SizedBox(width: 24),
            _kv('CVV', card.cvv, ink),
            const Spacer(),
            const Text('DailyFlutterUI', style: TextStyle(fontSize: 11, color: ink)),
          ]),
        ),
      ]),
    ]));
  }

  Widget _kv(String k, String v, Color ink) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(k, style: TextStyle(fontSize: 8, letterSpacing: 1, color: ink)),
        Text(v,
            style: const TextStyle(
                fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF2A2A2C))),
      ]);
}

class _SnowPainter extends CustomPainter {
  static final _pts = List.generate(30, (i) {
    final r = Random(i * 7 + 3);
    return Offset(r.nextDouble(), r.nextDouble());
  });

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = const Color(0xCCFFFFFF);
    for (var i = 0; i < _pts.length; i++) {
      canvas.drawCircle(
        Offset(_pts[i].dx * size.width, _pts[i].dy * size.height),
        i % 3 == 0 ? 2.2 : 1.2,
        p,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}