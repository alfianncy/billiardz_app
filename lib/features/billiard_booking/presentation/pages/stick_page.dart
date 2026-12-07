import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Item {
  String id;
  String jenis; // 'cue', 'case', atau 'aksesori'
  String nama;
  String tipe;
  String berat;
  String tip;
  String shaft;
  bool utama;

  _Item({
    required this.id,
    required this.jenis,
    required this.nama,
    this.tipe = '',
    this.berat = '',
    this.tip = '',
    this.shaft = '',
    this.utama = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'jenis': jenis,
    'nama': nama,
    'tipe': tipe,
    'berat': berat,
    'tip': tip,
    'shaft': shaft,
    'utama': utama,
  };

  factory _Item.fromJson(Map<String, dynamic> j) => _Item(
    id: '${j['id']}',
    jenis: '${j['jenis'] ?? 'cue'}',
    nama: '${j['nama'] ?? ''}',
    tipe: '${j['tipe'] ?? ''}',
    berat: '${j['berat'] ?? ''}',
    tip: '${j['tip'] ?? ''}',
    shaft: '${j['shaft'] ?? ''}',
    utama: j['utama'] == true,
  );
}

class StickPage extends StatefulWidget {
  const StickPage({super.key});

  @override
  State<StickPage> createState() => _StickPageState();
}

class _StickPageState extends State<StickPage> {
  static const Color _bg = Color(0xFFFBF8FF);
  static const Color _biru = Color(0xFF0000FF);
  static const Color _tonal = Color(0xFFEEEBFF);
  static const Color _garis = Color(0xFFE3E1F0);
  static const Color _teksUtama = Color(0xFF14142B);
  static const Color _teksKedua = Color(0xFF6B6B80);
  static const Color _merah = Color(0xFFDC2626);

  List<_Item> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  List<_Item> get _cues => _items.where((e) => e.jenis == 'cue').toList();
  List<_Item> get _lain => _items.where((e) => e.jenis != 'cue').toList();

  _Item? get _cueAktif {
    final c = _cues;
    for (final e in c) {
      if (e.utama) return e;
    }
    return c.isEmpty ? null : c.first;
  }

  Future<void> _muat() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('perlengkapan_list');
    List<_Item> hasil = [];
    if (raw != null) {
      try {
        final data = jsonDecode(raw);
        if (data is List) {
          hasil = data
              .whereType<Map>()
              .map((e) => _Item.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        }
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() {
      _items = hasil;
      _loading = false;
    });
  }

  Future<void> _simpanSemua() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'perlengkapan_list',
      jsonEncode(_items.map((e) => e.toJson()).toList()),
    );
    await prefs.setString('stick_nama', _cueAktif?.nama ?? '');
  }

  void _toast(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan), behavior: SnackBarBehavior.floating),
    );
  }

  // ------------------------------------------------------------
  // UBAH GEAR AKTIF
  // ------------------------------------------------------------
  void _ubahGear() {
    final cues = _cues;
    if (cues.isEmpty) {
      _toast('Belum ada stick. Tambahkan dulu.');
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pilih Gear Aktif',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: _teksUtama,
                ),
              ),
              const SizedBox(height: 8),
              for (final c in cues)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(c.nama),
                  subtitle: c.tipe.isEmpty ? null : Text(c.tipe),
                  trailing: identical(c, _cueAktif)
                      ? const Icon(Icons.check_circle, color: _biru)
                      : null,
                  onTap: () async {
                    setState(() {
                      for (final x in _items) {
                        if (x.jenis == 'cue') x.utama = identical(x, c);
                      }
                    });
                    await _simpanSemua();
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // TAMBAH / EDIT / HAPUS
  // ------------------------------------------------------------
  Widget _isian(TextEditingController c, String label, String hint) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _teksUtama,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: c,
            cursorColor: _biru,
            style: const TextStyle(fontSize: 15, color: _teksUtama),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                fontSize: 14,
                color: Color(0xFFA0A0BC),
              ),
              filled: true,
              fillColor: _tonal,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _form({_Item? item}) async {
    final edit = item != null;
    String jenis = item?.jenis ?? 'cue';
    bool utama = item?.utama ?? false;
    final nama = TextEditingController(text: item?.nama ?? '');
    final tipe = TextEditingController(text: item?.tipe ?? '');
    final berat = TextEditingController(text: item?.berat ?? '');
    final tip = TextEditingController(text: item?.tip ?? '');
    final shaft = TextEditingController(text: item?.shaft ?? '');

    final hasil = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              16 + MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    edit ? 'Edit Perlengkapan' : 'Tambah Perlengkapan Baru',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: _teksUtama,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final j in const [
                        ['cue', 'Stick'],
                        ['case', 'Tas / Case'],
                        ['aksesori', 'Aksesori'],
                      ])
                        ChoiceChip(
                          label: Text(j[1]),
                          selected: jenis == j[0],
                          onSelected: (_) => setS(() => jenis = j[0]),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _isian(
                    nama,
                    'Nama',
                    jenis == 'cue'
                        ? 'Predator P3 Matte Black'
                        : (jenis == 'case'
                              ? 'Instroke 2x4 Leather Case'
                              : 'Kamui Chalk 0.98b'),
                  ),
                  if (jenis == 'cue') ...[
                    _isian(tipe, 'Jenis Stick', 'Playing Cue / Break Cue'),
                    _isian(berat, 'Berat', '19.0 oz'),
                    _isian(tip, 'Tip', '12.4 mm (Kamui Soft)'),
                    _isian(shaft, 'Shaft', 'Carbon Revo'),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: _biru,
                      title: const Text('Jadikan stick utama'),
                      value: utama,
                      onChanged: (v) => setS(() => utama = v),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (edit) ...[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(ctx, 'hapus'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: _merah,
                              side: const BorderSide(color: _merah),
                              minimumSize: const Size.fromHeight(48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Hapus'),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(ctx, 'simpan'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _biru,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            minimumSize: const Size.fromHeight(48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('Simpan'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    if (hasil == 'hapus' && item != null) {
      setState(() => _items.removeWhere((e) => e.id == item.id));
      await _simpanSemua();
      _toast('Perlengkapan dihapus');
    } else if (hasil == 'simpan') {
      if (nama.text.trim().isEmpty) {
        _toast('Nama tidak boleh kosong.');
        return;
      }
      late final _Item target;
      setState(() {
        if (edit) {
          target = item;
          target.jenis = jenis;
          target.nama = nama.text.trim();
          target.tipe = tipe.text.trim();
          target.berat = berat.text.trim();
          target.tip = tip.text.trim();
          target.shaft = shaft.text.trim();
        } else {
          target = _Item(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            jenis: jenis,
            nama: nama.text.trim(),
            tipe: tipe.text.trim(),
            berat: berat.text.trim(),
            tip: tip.text.trim(),
            shaft: shaft.text.trim(),
          );
          _items.add(target);
        }
        if (target.jenis == 'cue') {
          if (utama || _cues.length == 1) {
            for (final x in _items) {
              if (x.jenis == 'cue') x.utama = identical(x, target);
            }
          } else {
            target.utama = false;
          }
        } else {
          target.utama = false;
        }
      });
      await _simpanSemua();
      _toast('Perlengkapan disimpan');
    }
  }

  // ============================================================
  // TAMPILAN
  // ============================================================
  @override
  Widget build(BuildContext context) {
    final aktif = _cueAktif;
    final subAktif = aktif == null
        ? 'Belum ada stick'
        : (aktif.shaft.isEmpty ? aktif.nama : '${aktif.nama} + ${aktif.shaft}');

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            _header(),
            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(color: _biru),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.sports_gymnastics_rounded,
                              size: 18,
                              color: _biru,
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'Gear Aktif Sesi Ini',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: _teksUtama,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: _ubahGear,
                              child: const Text(
                                'Ubah Gear',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: _biru,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        GestureDetector(
                          onTap: _ubahGear,
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: _garis),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: _tonal,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.straighten_rounded,
                                    color: _biru,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Stick Pribadi',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                          color: _teksUtama,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        subAktif,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: _teksKedua,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  color: _teksKedua,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        _judulBagian('Stick Pribadi (Cues)', _cues.length),
                        if (_cues.isEmpty)
                          _kosong('Belum ada stick. Ketuk + untuk menambah.')
                        else
                          for (final e in _cues) _kartuCue(e),
                        const SizedBox(height: 8),
                        _judulBagian('Tas & Aksesori', _lain.length),
                        if (_lain.isEmpty)
                          _kosong('Belum ada tas atau aksesori.')
                        else
                          for (final e in _lain) _kartuLain(e),
                        const SizedBox(height: 4),
                      ],
                    ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: _garis)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () => _form(),
                      icon: const Icon(Icons.add, size: 20),
                      label: const Text(
                        'Tambah Perlengkapan Baru',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _biru,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Data perlengkapan membantu kami merekomendasikan meja dan layanan penyetelan stik di arena.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 10.5, color: _teksKedua),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back_rounded, color: _teksUtama),
          ),
          const Expanded(
            child: Text(
              'Perlengkapan Billiard',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: _teksUtama,
              ),
            ),
          ),
          IconButton(
            onPressed: () => _form(),
            icon: const Icon(Icons.add_rounded, color: _biru, size: 26),
          ),
        ],
      ),
    );
  }

  Widget _judulBagian(String teks, int jumlah) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              teks,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: _teksUtama,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _tonal,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '$jumlah ITEM',
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: _teksKedua,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kosong(String teks) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _garis),
      ),
      child: Text(
        teks,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 12.5, color: _teksKedua),
      ),
    );
  }

  Widget _tag(String teks) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _tonal,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: _garis),
      ),
      child: Text(
        teks,
        style: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: _teksKedua,
        ),
      ),
    );
  }

  Widget _kartuCue(_Item e) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _garis),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        e.nama,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: _teksUtama,
                        ),
                      ),
                    ),
                    if (e.utama) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: _biru,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Utama',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (e.tipe.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    e.tipe,
                    style: const TextStyle(fontSize: 12, color: _teksKedua),
                  ),
                ],
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (e.berat.isNotEmpty) _tag('Berat: ${e.berat}'),
                    if (e.tip.isNotEmpty) _tag('Tip: ${e.tip}'),
                    if (e.shaft.isNotEmpty) _tag('Shaft: ${e.shaft}'),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _form(item: e),
            icon: const Icon(Icons.edit_outlined, size: 20, color: _teksKedua),
          ),
        ],
      ),
    );
  }

  Widget _kartuLain(_Item e) {
    final isCase = e.jenis == 'case';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _garis),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _tonal,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isCase ? Icons.work_outline_rounded : Icons.inventory_2_outlined,
              color: _biru,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isCase ? 'Cue Case' : 'Aksesori',
                  style: const TextStyle(fontSize: 11, color: _teksKedua),
                ),
                const SizedBox(height: 2),
                Text(
                  e.nama,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: _teksUtama,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _form(item: e),
            icon: const Icon(Icons.edit_outlined, size: 20, color: _teksKedua),
          ),
        ],
      ),
    );
  }
}