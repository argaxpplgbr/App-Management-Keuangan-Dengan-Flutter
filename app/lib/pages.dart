import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'clay.dart';
import 'store.dart';

const _pad = EdgeInsets.fromLTRB(22, 14, 22, 170);
const _avatarColors = [C.pink, C.lilac, C.peach, C.mint];

// ---------- helpers ----------

void toast(BuildContext c, String m) => ScaffoldMessenger.of(c).showSnackBar(SnackBar(
      content: Text(m),
      behavior: SnackBarBehavior.floating,
      backgroundColor: C.ink,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ));

Future<void> run(BuildContext c, Future<void> f, String ok) async {
  try {
    await f;
    if (c.mounted) toast(c, ok);
  } catch (e) {
    if (c.mounted) toast(c, '$e');
  }
}

Future<bool> confirm(BuildContext c, String msg) async =>
    await showDialog<bool>(
      context: c,
      builder: (d) => AlertDialog(
        backgroundColor: C.cream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        content: Text(msg, style: const TextStyle(fontSize: 17)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Hapus', style: TextStyle(color: C.expense))),
        ],
      ),
    ) ??
    false;

class Header extends StatelessWidget {
  const Header(this.title, this.sub, {super.key});
  final String title, sub;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700, height: 1.15)),
        const SizedBox(height: 4),
        Text(sub, style: const TextStyle(fontSize: 16, color: C.inkSoft)),
      ]);
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 26, bottom: 6),
        child: Text(text, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
      );
}

class Avatar extends StatelessWidget {
  const Avatar(this.m, {super.key, this.size = 56});
  final Member m;
  final double size;
  @override
  Widget build(BuildContext context) => Clay(
        color: _avatarColors[m.id % _avatarColors.length],
        radius: size / 2,
        padding: EdgeInsets.zero,
        child: SizedBox(width: size, height: size, child: Center(child: Text(m.emoji, style: TextStyle(fontSize: size * .5)))),
      );
}

class EmptyNote extends StatelessWidget {
  const EmptyNote(this.title, this.body, {super.key});
  final String title, body;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Clay(
          color: C.cream,
          child: Column(children: [
            const Text('🫧', style: TextStyle(fontSize: 40)),
            const SizedBox(height: 6),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(body, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, color: C.inkSoft)),
          ]),
        ),
      );
}

class ErrorView extends StatelessWidget {
  const ErrorView(this.msg, this.retry, {super.key});
  final String msg;
  final VoidCallback retry;
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Clay(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('😴', style: TextStyle(fontSize: 48)),
              const SizedBox(height: 8),
              Text(msg, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 18),
              ClayButton('Coba lagi', icon: Icons.refresh_rounded, onTap: retry),
            ]),
          ),
        ),
      );
}

class TxnTile extends StatelessWidget {
  const TxnTile(this.t, this.m, {super.key});
  final Txn t;
  final Member? m;
  @override
  Widget build(BuildContext context) {
    final color = t.isIncome ? C.income : C.expense;
    return Clay(
      radius: 24,
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        Clay(
          color: t.isIncome ? C.mint : C.pink,
          radius: 18,
          padding: EdgeInsets.zero,
          child: SizedBox(width: 48, height: 48, child: Center(child: Text(catEmoji(t.category), style: const TextStyle(fontSize: 24)))),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.category, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            if (t.note.isNotEmpty) Text(t.note, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14)),
            Text('${m?.name ?? 'Keluarga'}, ${DateFormat('d MMM', 'id_ID').format(t.date)}',
                style: const TextStyle(fontSize: 13, color: C.inkSoft)),
          ]),
        ),
        const SizedBox(width: 8),
        Text('${t.isIncome ? '+' : '-'}${rp.format(t.amount)}',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color)),
      ]),
    );
  }
}

// ---------- pages ----------

class HomePage extends StatelessWidget {
  const HomePage(this.s, {super.key});
  final Store s;

  @override
  Widget build(BuildContext context) {
    final used = s.income == 0 ? (s.expense > 0 ? 1.0 : 0.0) : s.expense / s.income;
    return ListView(padding: _pad, children: [
      Header('Halo, keluarga! 👋', DateFormat('MMMM yyyy', 'id_ID').format(DateTime.now())),
      const SizedBox(height: 20),
      Clay(
        color: C.lilac,
        radius: 36,
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Sisa uang bulan ini', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(rp.format(s.income - s.expense), style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: 18),
          Tube(value: used),
          const SizedBox(height: 10),
          Text(
            s.income == 0 ? 'Belum ada pemasukan bulan ini' : 'Sudah terpakai ${(used * 100).round()}% dari pemasukan',
            style: const TextStyle(fontSize: 15),
          ),
        ]),
      ),
      const SizedBox(height: 22),
      Row(children: [
        Expanded(child: _stat('Uang masuk', s.income, C.income, Icons.south_west_rounded)),
        const SizedBox(width: 18),
        Expanded(child: _stat('Uang keluar', s.expense, C.expense, Icons.north_east_rounded)),
      ]),
      const SectionTitle('Siapa yang belanja bulan ini'),
      SizedBox(
        height: 164,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          itemCount: s.members.length,
          separatorBuilder: (_, __) => const SizedBox(width: 18),
          itemBuilder: (_, i) {
            final m = s.members[i];
            return SizedBox(
              width: 112,
              child: Clay(
                radius: 28,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                child: Column(children: [
                  Avatar(m),
                  const SizedBox(height: 8),
                  Text(m.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  FittedBox(child: Text(rp.format(s.spent(m.id)), style: const TextStyle(fontSize: 14, color: C.inkSoft))),
                ]),
              ),
            );
          },
        ),
      ),
      const SectionTitle('Catatan terakhir'),
      const SizedBox(height: 8),
      if (s.txns.isEmpty)
        const EmptyNote('Belum ada catatan', 'Ketuk "Catat uang" untuk mencatat pemasukan atau pengeluaran pertama.')
      else
        for (final t in s.txns.take(4)) Padding(padding: const EdgeInsets.only(bottom: 16), child: TxnTile(t, s.member(t.memberId))),
    ]);
  }

  Widget _stat(String label, int v, Color color, IconData icon) => Clay(
        radius: 26,
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(fontSize: 15, color: C.inkSoft)),
          ]),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(rp.format(v), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: color)),
          ),
        ]),
      );
}

class TxnPage extends StatefulWidget {
  const TxnPage(this.s, {super.key});
  final Store s;
  @override
  State<TxnPage> createState() => _TxnPageState();
}

class _TxnPageState extends State<TxnPage> {
  int? filter; // null semua, 1 masuk, 0 keluar

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final list = s.txns.where((t) => filter == null || t.isIncome == (filter == 1)).toList();
    return ListView(padding: _pad, children: [
      const Header('Catatan uang', 'Geser ke kiri untuk menghapus'),
      const SizedBox(height: 18),
      Pick<int?>(
        items: const [(null, 'Semua'), (1, 'Uang masuk'), (0, 'Uang keluar')],
        value: filter,
        onChanged: (v) => setState(() => filter = v),
      ),
      const SizedBox(height: 22),
      if (list.isEmpty)
        const EmptyNote('Belum ada catatan', 'Catatan yang kamu tambahkan akan muncul di sini.')
      else
        for (final t in list)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Dismissible(
              key: ValueKey(t.id),
              direction: DismissDirection.endToStart,
              background: const Align(
                alignment: Alignment.centerRight,
                child: Padding(padding: EdgeInsets.only(right: 24), child: Icon(Icons.delete_rounded, color: C.expense, size: 30)),
              ),
              // Hapus di server dulu; daftar menyusut sendiri saat data dimuat ulang.
              confirmDismiss: (_) async {
                await run(context, s.send('DELETE', '/api/transactions/${t.id}'), 'Catatan dihapus');
                return false;
              },
              child: TxnTile(t, s.member(t.memberId)),
            ),
          ),
    ]);
  }
}

class GoalPage extends StatelessWidget {
  const GoalPage(this.s, {super.key});
  final Store s;

  @override
  Widget build(BuildContext context) {
    return ListView(padding: _pad, children: [
      const Header('Target keluarga', 'Menabung bareng untuk impian bersama'),
      const SizedBox(height: 18),
      if (s.goals.isEmpty)
        const EmptyNote('Belum ada target', 'Mulai dari impian pertama, misalnya liburan atau dana darurat.')
      else
        for (final g in s.goals)
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Clay(
              radius: 32,
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(g.emoji, style: const TextStyle(fontSize: 34)),
                  const SizedBox(width: 12),
                  Expanded(child: Text(g.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600))),
                  IconButton(
                    tooltip: 'Hapus target',
                    icon: const Icon(Icons.delete_outline_rounded, color: C.inkSoft),
                    onPressed: () async {
                      if (await confirm(context, 'Hapus target "${g.title}"?') && context.mounted) {
                        await run(context, s.send('DELETE', '/api/goals/${g.id}'), 'Target dihapus');
                      }
                    },
                  ),
                ]),
                const SizedBox(height: 14),
                Tube(value: g.saved / g.target, color: g.saved >= g.target ? C.income : C.grape),
                const SizedBox(height: 10),
                Text(
                  g.saved >= g.target ? 'Tercapai! 🎉 ${rp.format(g.saved)}' : '${rp.format(g.saved)} dari ${rp.format(g.target)}',
                  style: const TextStyle(fontSize: 15),
                ),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerRight,
                  child: ClayButton('Tabung', small: true, icon: Icons.savings_rounded, color: C.pink,
                      onTap: () => showSheet(context, (_) => AmountSheet('Tabung untuk ${g.title}', (n) => s.contribute(g.id, n)))),
                ),
              ]),
            ),
          ),
    ]);
  }
}

class MemberPage extends StatelessWidget {
  const MemberPage(this.s, {super.key});
  final Store s;

  @override
  Widget build(BuildContext context) {
    return ListView(padding: _pad, children: [
      const Header('Anggota keluarga', 'Siapa saja yang ikut mencatat'),
      const SizedBox(height: 18),
      Wrap(spacing: 20, runSpacing: 22, children: [
        for (final m in s.members)
          LayoutBuilder(builder: (context, _) {
            final w = (MediaQuery.sizeOf(context).width.clamp(0, 520) - 44 - 20) / 2;
            return SizedBox(
              width: w,
              child: Clay(
                radius: 30,
                padding: const EdgeInsets.fromLTRB(12, 8, 4, 18),
                child: Column(children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      tooltip: 'Hapus ${m.name}',
                      icon: const Icon(Icons.close_rounded, color: C.inkSoft, size: 20),
                      onPressed: () async {
                        if (await confirm(context, 'Hapus anggota ${m.name}?') && context.mounted) {
                          await run(context, s.send('DELETE', '/api/members/${m.id}'), '${m.name} dihapus');
                        }
                      },
                    ),
                  ),
                  Avatar(m, size: 72),
                  const SizedBox(height: 10),
                  Text(m.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  Text('Keluar ${rp.format(s.spent(m.id))}', style: const TextStyle(fontSize: 13, color: C.inkSoft)),
                ]),
              ),
            );
          }),
      ]),
    ]);
  }
}

// ---------- bottom sheets ----------

Future<void> showSheet(BuildContext c, WidgetBuilder b) => showModalBottomSheet(
      context: c,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 520),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(12, 0, 12, 12 + MediaQuery.viewInsetsOf(ctx).bottom),
        child: Clay(
          color: C.bg,
          radius: 36,
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
          child: SingleChildScrollView(child: b(ctx)),
        ),
      ),
    );

/// Judul + isian + tombol simpan. onSave boleh melempar String untuk menampilkan pesan.
class SheetBody extends StatefulWidget {
  const SheetBody({super.key, required this.title, required this.children, required this.onSave});
  final String title;
  final List<Widget> children;
  final Future<void> Function() onSave;
  @override
  State<SheetBody> createState() => _SheetBodyState();
}

class _SheetBodyState extends State<SheetBody> {
  String? err;
  bool busy = false;

  Future<void> _go() async {
    setState(() {
      err = null;
      busy = true;
    });
    try {
      await widget.onSave();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          err = '$e';
          busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Text(widget.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
        const SizedBox(height: 18),
        ...widget.children,
        if (err != null) Padding(padding: const EdgeInsets.only(top: 14), child: Text(err!, style: const TextStyle(color: C.expense, fontSize: 15, fontWeight: FontWeight.w500))),
        const SizedBox(height: 20),
        SizedBox(width: double.infinity, child: ClayButton(busy ? 'Menyimpan...' : 'Simpan', onTap: busy ? null : _go)),
      ]);
}

Widget _label(String t) => Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 10),
      child: Text(t, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
    );

class TxnSheet extends StatefulWidget {
  const TxnSheet(this.s, {super.key});
  final Store s;
  @override
  State<TxnSheet> createState() => _TxnSheetState();
}

class _TxnSheetState extends State<TxnSheet> {
  bool income = false;
  String cat = expenseCats.keys.first;
  late int? memberId = widget.s.members.firstOrNull?.id;
  final amount = TextEditingController(), note = TextEditingController();
  int get n => int.tryParse(amount.text) ?? 0;

  @override
  void dispose() {
    amount.dispose();
    note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cats = income ? incomeCats : expenseCats;
    return SheetBody(
      title: 'Catat uang',
      onSave: () {
        if (n <= 0) throw 'Isi jumlah uangnya dulu';
        if (memberId == null) throw 'Tambahkan anggota keluarga dulu';
        return widget.s.addTxn(memberId!, income, cat, n, note.text);
      },
      children: [
        Pick<bool>(
          items: const [(false, 'Uang keluar'), (true, 'Uang masuk')],
          value: income,
          onChanged: (v) => setState(() {
            income = v;
            cat = (v ? incomeCats : expenseCats).keys.first;
          }),
        ),
        _label('Jumlah'),
        ClayField(controller: amount, hint: '0', number: true, prefix: 'Rp ', onChanged: (_) => setState(() {})),
        if (n > 0) Padding(padding: const EdgeInsets.only(top: 6, left: 6), child: Text(rp.format(n), style: const TextStyle(color: C.inkSoft))),
        _label('Kategori'),
        Pick<String>(items: [for (final e in cats.entries) (e.key, '${e.value} ${e.key}')], value: cat, onChanged: (v) => setState(() => cat = v)),
        _label('Dicatat oleh'),
        Pick<int>(items: [for (final m in widget.s.members) (m.id, '${m.emoji} ${m.name}')], value: memberId, onChanged: (v) => setState(() => memberId = v)),
        _label('Catatan'),
        ClayField(controller: note, hint: 'Opsional, misalnya belanja sayur'),
      ],
    );
  }
}

class GoalSheet extends StatefulWidget {
  const GoalSheet(this.s, {super.key});
  final Store s;
  @override
  State<GoalSheet> createState() => _GoalSheetState();
}

class _GoalSheetState extends State<GoalSheet> {
  String emoji = '🏖️';
  final title = TextEditingController(), target = TextEditingController();

  @override
  void dispose() {
    title.dispose();
    target.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SheetBody(
        title: 'Target baru',
        onSave: () {
          final t = int.tryParse(target.text) ?? 0;
          if (title.text.trim().isEmpty) throw 'Beri nama targetnya dulu';
          if (t <= 0) throw 'Isi nominal target dulu';
          return widget.s.addGoal(title.text, emoji, t);
        },
        children: [
          ClayField(controller: title, hint: 'Nama target, misalnya Liburan'),
          _label('Nominal target'),
          ClayField(controller: target, hint: '0', number: true, prefix: 'Rp '),
          _label('Ikon'),
          Pick<String>(items: [for (final e in ['🏖️', '🏠', '🚗', '🎓', '🛟', '🎁', '🐷']) (e, e)], value: emoji, onChanged: (v) => setState(() => emoji = v)),
        ],
      );
}

class MemberSheet extends StatefulWidget {
  const MemberSheet(this.s, {super.key});
  final Store s;
  @override
  State<MemberSheet> createState() => _MemberSheetState();
}

class _MemberSheetState extends State<MemberSheet> {
  String emoji = '👨';
  final name = TextEditingController();

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SheetBody(
        title: 'Tambah anggota',
        onSave: () => widget.s.addMember(name.text, emoji),
        children: [
          ClayField(controller: name, hint: 'Nama, misalnya Nenek'),
          _label('Pilih wajah'),
          Pick<String>(items: [for (final e in ['👨', '👩', '🧒', '👧', '👴', '👵', '🐶']) (e, e)], value: emoji, onChanged: (v) => setState(() => emoji = v)),
        ],
      );
}

class AmountSheet extends StatefulWidget {
  const AmountSheet(this.title, this.onSave, {super.key});
  final String title;
  final Future<void> Function(int) onSave;
  @override
  State<AmountSheet> createState() => _AmountSheetState();
}

class _AmountSheetState extends State<AmountSheet> {
  final amount = TextEditingController();

  @override
  void dispose() {
    amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SheetBody(
        title: widget.title,
        onSave: () {
          final n = int.tryParse(amount.text) ?? 0;
          if (n <= 0) throw 'Isi jumlah uangnya dulu';
          return widget.onSave(n);
        },
        children: [ClayField(controller: amount, hint: '0', number: true, prefix: 'Rp ')],
      );
}
