import 'package:flutter/material.dart';

class TransfersPage extends StatefulWidget {
  const TransfersPage({super.key});
  @override
  State<TransfersPage> createState() => _TransfersPageState();
}

class _TransfersPageState extends State<TransfersPage> {
  bool send = true;
  int? picked;

  static const people = [
    ('Alex', Color(0xFFE9A23B)),
    ('Priya', Color(0xFFD9704A)),
    ('Marcus', Color(0xFF8FA3B8)),
    ('Sofia', Color(0xFFB88AD6)),
    ('Jonah', Color(0xFF6BBF8A)),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(padding: EdgeInsets.zero, children: [
      SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: Row(children: [
            const Expanded(
              child: Text('Transfers',
                  style: TextStyle(
                      color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700)),
            ),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white24),
              ),
              child: const Icon(Icons.qr_code_scanner, color: Colors.white, size: 18),
            ),
          ]),
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: _toggle(),
      ),
      const SizedBox(height: 20),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: AnimatedSwitcher(
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.centerLeft,
            children: [...previous, if (current != null) current],
          ),
          duration: const Duration(milliseconds: 200),
          child: Text(send ? 'Quick send' : 'Quick request',
              key: ValueKey(send),
              style: const TextStyle(color: Colors.white54, fontSize: 12)),
        ),
      ),
      const SizedBox(height: 10),
      SizedBox(
        height: 86,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            _avatar('New', null, null, isNew: true),
            for (var i = 0; i < people.length; i++)
              _avatar(people[i].$1, people[i].$2, i),
          ],
        ),
      ),
      const SizedBox(height: 20),
      Container(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 130),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: const [
            Expanded(child: _Tile(Icons.account_balance_outlined, 'To bank')),
            Expanded(child: _Tile(Icons.qr_code_2, 'Pay by QR')),
            Expanded(child: _Tile(Icons.groups_outlined, 'Split bill')),
            Expanded(child: _Tile(Icons.currency_exchange, 'Exchange')),
          ]),
          const SizedBox(height: 26),
          _header('Scheduled', 'Manage'),
          const SizedBox(height: 10),
          _scheduled('NOV', '11', 'Savings pot', 'Holiday fund · Weekly', '\R150.00', 'in 2 days'),
          const SizedBox(height: 10),
          _scheduled('NOV', '14', 'Rent', 'To Marcus Lee · Monthly', '\R1,450.00', 'in 5 days'),
          const SizedBox(height: 26),
          _header('Activity', 'See all'),
          const SizedBox(height: 10),
          const Text('Today', style: TextStyle(color: Colors.black45, fontSize: 12)),
          _activity('Priya Shah', 'Received · Dinner · 1:24pm', '+\R64.50',
              const Color(0xFFD9704A), positive: true),
          _activity('Alex Morgan', 'Sent · Concert tickets · 9:10am', '-\$1,050.00',
              const Color(0xFFE9A23B)),
          const SizedBox(height: 10),
          const Text('Yesterday', style: TextStyle(color: Colors.black45, fontSize: 12)),
          _activity('Marcus Lee', 'Sent · Rent · 6:02pm', '-\R1,450.00',
              const Color(0xFF8FA3B8)),
        ]),
      ),
    ]);
  }

  Widget _toggle() {
    Widget seg(String label, IconData icon, bool value) => Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => send = value),
        child: Center(
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 16, color: send == value ? Colors.black : Colors.white70),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: send == value ? Colors.black : Colors.white70)),
          ]),
        ),
      ),
    );
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0x22FFFFFF),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(children: [
        AnimatedAlign(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          alignment: send ? Alignment.centerLeft : Alignment.centerRight,
          child: FractionallySizedBox(
            widthFactor: 0.5,
            heightFactor: 1,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ),
        Row(children: [
          seg('Send', Icons.file_upload_outlined, true),
          seg('Request', Icons.file_download_outlined, false),
        ]),
      ]),
    );
  }

  Widget _avatar(String name, Color? color, int? index, {bool isNew = false}) {
    final selected = picked == index && !isNew;
    return GestureDetector(
      onTap: isNew ? null : () => setState(() => picked = index),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Column(children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 56,
            height: 56,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                  color: selected ? Colors.white : Colors.transparent, width: 2),
            ),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isNew ? Colors.transparent : color,
                border: isNew ? Border.all(color: Colors.white38) : null,
              ),
              child: Center(
                child: isNew
                    ? const Icon(Icons.add, color: Colors.white, size: 20)
                    : Text(name[0],
                    style: const TextStyle(
                        color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(name, style: const TextStyle(color: Colors.white70, fontSize: 11)),
        ]),
      ),
    );
  }

  Widget _header(String title, String action) => Row(children: [
    Expanded(
      child: Text(title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
    ),
    Text(action, style: const TextStyle(color: Colors.black45, fontSize: 12)),
  ]);

  Widget _scheduled(String month, String day, String title, String sub,
      String amount, String when) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x1F000000)),
      ),
      child: Row(children: [
        Container(
          width: 44,
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0x0F000000),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(month, style: const TextStyle(fontSize: 9, color: Colors.black45)),
            Text(day, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ]),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(sub, style: const TextStyle(color: Colors.black45, fontSize: 11)),
          ]),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(amount, style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(when, style: const TextStyle(color: Colors.black45, fontSize: 11)),
        ]),
      ]),
    );
  }

  Widget _activity(String name, String sub, String amount, Color color,
      {bool positive = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: color,
          child: Text(name[0],
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(sub, style: const TextStyle(color: Colors.black45, fontSize: 11)),
          ]),
        ),
        Text(amount,
            style: TextStyle(
                fontWeight: FontWeight.w700,
                color: positive ? const Color(0xFF12A150) : Colors.black)),
      ]),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Tile(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0x1F000000)),
        ),
        child: Icon(icon, color: Colors.black87),
      ),
      const SizedBox(height: 6),
      Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
    ]);
  }
}
