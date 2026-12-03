import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

// Emulator Android mengakses komputer lewat 10.0.2.2. Perangkat fisik: ganti dengan IP laptop.
String get baseUrl => (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
    ? 'http://10.0.2.2:5080'
    : 'http://localhost:5080';

final rp = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

const expenseCats = {
  'Makan': '🍚', 'Belanja': '🛒', 'Listrik & air': '💡', 'Sekolah': '🎒',
  'Transport': '🚌', 'Hiburan': '🎈', 'Kesehatan': '💊', 'Lainnya': '✨',
};
const incomeCats = {'Gaji': '💼', 'Uang saku': '🪙', 'Usaha': '🏪', 'Lainnya': '✨'};
String catEmoji(String c) => expenseCats[c] ?? incomeCats[c] ?? '✨';

class Member {
  Member(Map j) : id = j['id'], name = j['name'], emoji = j['emoji'];
  final int id;
  final String name, emoji;
}

class Txn {
  Txn(Map j)
      : id = j['id'], memberId = j['memberId'], isIncome = j['isIncome'],
        category = j['category'], amount = j['amount'], note = j['note'] ?? '',
        date = DateTime.parse(j['date']);
  final int id, memberId, amount;
  final bool isIncome;
  final String category, note;
  final DateTime date;
}

class Goal {
  Goal(Map j) : id = j['id'], title = j['title'], emoji = j['emoji'], target = j['target'], saved = j['saved'];
  final int id, target, saved;
  final String title, emoji;
}

class Store extends ChangeNotifier {
  List<Member> members = [];
  List<Txn> txns = [];
  List<Goal> goals = [];
  bool loading = true;
  String? error;

  Uri _u(String p) => Uri.parse('$baseUrl$p');

  Future<void> load() async {
    try {
      final r = await Future.wait([http.get(_u('/api/members')), http.get(_u('/api/transactions')), http.get(_u('/api/goals'))]);
      List l(int i) => jsonDecode(utf8.decode(r[i].bodyBytes)) as List;
      members = l(0).map((e) => Member(e)).toList();
      txns = l(1).map((e) => Txn(e)).toList();
      goals = l(2).map((e) => Goal(e)).toList();
      error = null;
    } catch (_) {
      error = 'Belum bisa terhubung ke server. Pastikan backend sudah berjalan di $baseUrl lalu coba lagi.';
    }
    loading = false;
    notifyListeners();
  }

  /// Kirim perubahan ke server lalu muat ulang. Melempar String pesan yang siap ditampilkan.
  Future<void> send(String method, String path, [Map<String, dynamic>? body]) async {
    try {
      final r = method == 'POST'
          ? await http.post(_u(path), headers: {'Content-Type': 'application/json'}, body: jsonEncode(body))
          : await http.delete(_u(path));
      if (r.statusCode >= 400) throw utf8.decode(r.bodyBytes).replaceAll('"', '');
    } catch (e) {
      throw e is String ? e : 'Tidak bisa terhubung ke server.';
    }
    await load();
  }

  Future<void> addTxn(int memberId, bool isIncome, String category, int amount, String note) => send('POST', '/api/transactions', {
        'memberId': memberId, 'isIncome': isIncome, 'category': category, 'amount': amount,
        'note': note, 'date': DateTime.now().toIso8601String(),
      });
  Future<void> addMember(String name, String emoji) => send('POST', '/api/members', {'name': name, 'emoji': emoji});
  Future<void> addGoal(String title, String emoji, int target) => send('POST', '/api/goals', {'title': title, 'emoji': emoji, 'target': target});
  Future<void> contribute(int id, int amount) => send('POST', '/api/goals/$id/contribute', {'amount': amount});

  Member? member(int id) => members.where((m) => m.id == id).firstOrNull;

  List<Txn> get monthTxns {
    final n = DateTime.now();
    return txns.where((t) => t.date.year == n.year && t.date.month == n.month).toList();
  }

  int spent(int memberId) =>
      monthTxns.where((t) => !t.isIncome && t.memberId == memberId).fold(0, (s, t) => s + t.amount);
  int get income => monthTxns.where((t) => t.isIncome).fold(0, (s, t) => s + t.amount);
  int get expense => monthTxns.where((t) => !t.isIncome).fold(0, (s, t) => s + t.amount);
}
