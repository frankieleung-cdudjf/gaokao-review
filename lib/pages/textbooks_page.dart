import 'package:flutter/material.dart';
import '../main.dart';

class TextbooksPage extends StatefulWidget {
  const TextbooksPage({Key? key}) : super(key: key);

  @override
  State<TextbooksPage> createState() => _TextbooksPageState();
}

class _TextbooksPageState extends State<TextbooksPage> {
  final List<_Book> _books = [
    _Book('空间距离五种情形-纯几何法与向量....pdf', '822 KB'),
    _Book('新课标初一英语-纯语法讲义.pdf', '1.1 MB'),
    _Book('普通高中教科书·物理必修第三册.pdf', '20.6 MB'),
    _Book('普通高中教科书·数学（A版）选择性必...', '38.2 MB'),
  ];

  void _addBook() {
    setState(() {
      _books.add(_Book('新导入的教材.pdf', '2.4 MB'));
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('已从「文件」App 导入教材（演示）'),
          duration: Duration(seconds: 2)),
    );
  }

  void _bookMenu(_Book book) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(book.name, style: const TextStyle(fontSize: 14, color: AppTheme.textGrey), maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            _menuTile(Icons.edit_outlined, '重命名', () {
              Navigator.pop(context);
              _renameBook(book);
            }),
            _menuTile(Icons.ios_share, '分享', () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('已调起系统分享面板（演示）')),
              );
            }),
            _menuTile(Icons.open_in_new, '用其他 App 打开', () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('已调起系统「打开方式」（演示）')),
              );
            }),
            _menuTile(Icons.delete_outline, '删除', () {
              Navigator.pop(context);
              setState(() => _books.remove(book));
            }, isDestructive: true),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _menuTile(IconData icon, String label, VoidCallback onTap, {bool isDestructive = false}) {
    return ListTile(
      leading: Icon(icon, color: isDestructive ? Colors.red : AppTheme.primary),
      title: Text(label, style: TextStyle(color: isDestructive ? Colors.red : AppTheme.textDark)),
      onTap: onTap,
    );
  }

  void _renameBook(_Book book) {
    final controller = TextEditingController(text: book.name);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('重命名', style: TextStyle(fontSize: 17)),
        content: TextField(controller: controller, decoration: const InputDecoration(hintText: '输入新名称')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
          TextButton(
            onPressed: () {
              setState(() => book.name = controller.text);
              Navigator.pop(context);
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const PageHeader(title: '我的教材书架', subtitle: '导入 PDF / Word 教材，App 内直接阅读'),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.72,
                    children: _books.map((b) => _buildBookCard(b)).toList(),
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    '长按书籍卡片可重命名、删除、分享或用其他 App 打开。',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: AppTheme.textGrey.withOpacity(0.8)),
                  ),
                ),
                const SizedBox(height: 14),
                Center(
                  child: GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('导入诊断：当前书架文件均可正常解析'),
                            duration: Duration(seconds: 2)),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]),
                      child: const Text('导入诊断', style: TextStyle(fontSize: 13, color: AppTheme.textDark)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 20,
            bottom: 96,
            child: GestureDetector(
              onTap: _addBook,
              child: Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: AppTheme.primary.withOpacity(0.4), blurRadius: 16, offset: const Offset(0, 8))],
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 28),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookCard(_Book b) {
    return GlassCard(
      padding: const EdgeInsets.all(10),
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('阅读器打开：${b.name}'), duration: const Duration(seconds: 2)),
        );
      },
      onLongPress: () => _bookMenu(b),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(color: const Color(0xFFF5F6FA), borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.picture_as_pdf_outlined, color: Color(0xFFB9C0CE), size: 40),
            ),
          ),
          const SizedBox(height: 8),
          Text(b.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: AppTheme.textDark, height: 1.3)),
          const SizedBox(height: 4),
          Text('PDF · ${b.size}', style: const TextStyle(fontSize: 10, color: AppTheme.textGrey)),
        ],
      ),
    );
  }
}

class _Book {
  String name;
  final String size;
  _Book(this.name, this.size);
}
