import 'package:flutter/material.dart';
import '../main.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _autoCheck = false;
  String _channel = 'DeepSeek';
  final TextEditingController _keyController = TextEditingController(
      text: 'sk-xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx');
  final TextEditingController _modelController = TextEditingController(text: 'deepseek-chat');

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Center(child: Text('设置', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.textDark))),
            ),
            const SizedBox(height: 12),
            _sectionTitle('版本更新'),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GlassCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(color: AppTheme.primarySoft, borderRadius: BorderRadius.circular(12)),
                          child: const Icon(Icons.system_update, color: AppTheme.primary, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('版本 1.0.0', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
                              SizedBox(height: 3),
                              Text('上次检查：2026/12/9 04:12:22', style: TextStyle(fontSize: 11, color: AppTheme.textGrey)),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('已是最新版本'), duration: Duration(seconds: 2)),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(color: const Color(0xFFF0F2F7), borderRadius: BorderRadius.circular(18)),
                            child: const Text('检查更新', style: TextStyle(fontSize: 12, color: AppTheme.textDark)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('自动检测新版本', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textDark)),
                              SizedBox(height: 4),
                              Text('开启后启动时自动检查，发现新版只提醒一次；关闭后启动不做任何检查', style: TextStyle(fontSize: 10, color: AppTheme.textGrey, height: 1.3)),
                            ],
                          ),
                        ),
                        Switch(
                          value: _autoCheck,
                          onChanged: (v) => setState(() => _autoCheck = v),
                          activeColor: AppTheme.primary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            _sectionTitle('AI 解题'),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GlassCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('渠道', style: TextStyle(fontSize: 12, color: AppTheme.textGrey)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(color: const Color(0xFFF0F2F7), borderRadius: BorderRadius.circular(14)),
                      child: Row(
                        children: ['DeepSeek', '豆包'].map((c) {
                          final active = c == _channel;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _channel = c),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: active ? Colors.white : Colors.transparent,
                                  borderRadius: BorderRadius.circular(11),
                                  boxShadow: active ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)] : null,
                                ),
                                child: Center(child: Text(c, style: TextStyle(fontSize: 13, color: active ? AppTheme.textDark : AppTheme.textGrey, fontWeight: active ? FontWeight.w600 : FontWeight.normal))),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('API Key（只保存在本机，不会上传）', style: TextStyle(fontSize: 12, color: AppTheme.textGrey)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _keyController,
                      obscureText: true,
                      decoration: _inputDecoration('输入 API Key'),
                    ),
                    const SizedBox(height: 14),
                    const Text('模型名', style: TextStyle(fontSize: 12, color: AppTheme.textGrey)),
                    const SizedBox(height: 8),
                    TextField(controller: _modelController, decoration: _inputDecoration('模型名')),
                    const SizedBox(height: 12),
                    const Text('已填写 Key。解题走视觉模型（DeepSeek 默认 deepseek-chat；豆包默认 doubao-seed-1-6-vision），图片发往所选渠道。', style: TextStyle(fontSize: 10, color: AppTheme.textGrey, height: 1.4)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            _sectionTitle('下载管理'),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GlassCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(color: const Color(0xFFFFEBE3), borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.download_outlined, color: Color(0xFFF5845A), size: 22),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text('下载管理', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textDark)),
                    ),
                    Icon(Icons.chevron_right, color: AppTheme.textGrey),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.textGrey)),
      );

  InputDecoration _inputDecoration(String hint) => InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFF7F8FB),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      );
}
