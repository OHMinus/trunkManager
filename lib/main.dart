import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MyApp());
}

class Equipment {
  final String? id;
  final String name;
  final String category;
  bool isChecked;

  Equipment({
    this.id,
    required this.name,
    required this.category,
    this.isChecked = false,
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Barcode Checker',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  String _barcodeBuffer = "";
  late List<Equipment> _equipmentList;

  @override
  void initState() {
    super.initState();
    _equipmentList = [
      Equipment(id: '0100100', name: '団ファゴット', category: 'Dr'),
      Equipment(id: '0100200', name: '団オーボエ', category: 'Dr'),
      Equipment(name: 'フルート紙袋', category: 'Fl'),
      Equipment(name: 'アルトクラ', category: 'Cl'),
      Equipment(name: 'エスクラ', category: 'Cl'),
      Equipment(name: '団B♭クラ1', category: 'Cl'),
      Equipment(name: '団B♭クラ2', category: 'Cl'),
      Equipment(name: 'クラ原譜袋', category: 'Cl'),
      Equipment(name: 'ショート管バス', category: 'Cl'),
      Equipment(name: 'バスクラ椅子(黒)', category: 'Cl'),
      Equipment(name: 'バスクラ椅子(茶)', category: 'Cl'),
      Equipment(name: '団ソプラノ', category: 'Sax'),
      Equipment(name: '新団アルト', category: 'Sax'),
      Equipment(name: '旧団アルト', category: 'Sax'),
      Equipment(name: '団テナー', category: 'Sax'),
      Equipment(name: '新団バリ', category: 'Sax'),
      Equipment(name: '旧団バリ', category: 'Sax'),
      Equipment(name: 'ガムテ', category: 'Sax'),
      Equipment(name: 'バリえもん', category: 'Sax'),
      Equipment(name: 'ペットミュート', category: 'Tp'),
      Equipment(name: 'ホルンミュート', category: 'Hr'),
      Equipment(name: '緑ソフト', category: 'Hr'),
      Equipment(name: '黒ソフト', category: 'Hr'),
      Equipment(name: 'グレーハード', category: 'Hr'),
      Equipment(name: '茶箱', category: 'Hr'),
      Equipment(name: 'ベージュ箱（取手ぐるぐる）', category: 'Hr'),
      Equipment(name: 'ベージュ箱（４番札）', category: 'Hr'),
      Equipment(name: '黒箱', category: 'Hr'),
      Equipment(name: 'ボーンミュート', category: 'Tb'),
      Equipment(name: '爆炎', category: 'Tb'),
      Equipment(name: '氷刃', category: 'Tb'),
      Equipment(name: 'マリン', category: 'Tb'),
      Equipment(name: '団ユーフォ1(☆マーク)', category: 'Euph'),
      Equipment(name: '団ユーフォ2(ガムテープ)', category: 'Euph'),
    ];
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    super.dispose();
  }

  bool _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.enter) {
        if (_barcodeBuffer.isNotEmpty) {
          _processBarcode(_barcodeBuffer);
          _barcodeBuffer = "";
        }
        return true;
      } else {
        final char = event.character;
        if (char != null && char.isNotEmpty) {
          _barcodeBuffer += char;
        }
      }
    }
    return false;
  }

  void _processBarcode(String barcode) {
    final index = _equipmentList.indexWhere((eq) => eq.id == barcode);
    if (index != -1) {
      setState(() {
        _equipmentList[index].isChecked = !_equipmentList[index].isChecked;
      });
      final itemName = _equipmentList[index].name;
      final isChecked = _equipmentList[index].isChecked;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${isChecked ? "Checked" : "Unchecked"}: $itemName'),
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('IDが見つかりません: $barcode'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Map<String, List<Equipment>> get groupedEquipment {
    final map = <String, List<Equipment>>{};
    for (final eq in _equipmentList) {
      map.putIfAbsent(eq.category, () => []).add(eq);
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final groups = groupedEquipment;
    final categories = groups.keys.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('楽器チェックリスト'),
      ),
      body: ListView.builder(
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final items = groups[category]!;
          return ExpansionTile(
            title: Text(category),
            children: items.map((eq) {
              return CheckboxListTile(
                title: Text(eq.name),
                subtitle: eq.id != null ? Text('ID: ${eq.id}') : null,
                value: eq.isChecked,
                onChanged: (bool? value) {
                  setState(() {
                    eq.isChecked = value ?? false;
                  });
                },
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
