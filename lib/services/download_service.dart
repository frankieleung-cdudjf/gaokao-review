import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

/// 真实音频下载服务：从音源提供的 URL 下载到本地，带进度回调。
/// 仅下载音源返回、用户有权访问的音频，不破解任何版权保护。
class DownloadService {
  static final DownloadService instance = DownloadService._();
  DownloadService._();

  final Dio _dio = Dio();
  final Map<String, double> progress = {};

  Future<String> get _dir async {
    final dir = await getExternalStorageDirectory();
    Directory d;
    if (dir != null) {
      d = Directory('${dir.path}/melody');
    } else {
      final appDir = await getApplicationDocumentsDirectory();
      d = Directory('${appDir.path}/melody');
    }
    if (!d.existsSync()) d.createSync(recursive: true);
    return d.path;
  }

  /// 下载音频文件，返回本地路径。onProgress 回调 0~1 进度。
  Future<String> download({
    required String url,
    required String fileName,
    void Function(double)? onProgress,
  }) async {
    final dir = await _dir;
    final safeName = fileName.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    final savePath = '$dir/$safeName.mp3';
    progress[fileName] = 0;

    await _dio.download(
      url,
      savePath,
      onReceiveProgress: (received, total) {
        if (total > 0) {
          final p = received / total;
          progress[fileName] = p;
          onProgress?.call(p);
        }
      },
      options: Options(headers: {'User-Agent': 'Mozilla/5.0'}),
    );
    progress[fileName] = 1;
    return savePath;
  }

  Future<List<File>> listDownloads() async {
    final dir = await _dir;
    final d = Directory(dir);
    if (!d.existsSync()) return [];
    return d.listSync().whereType<File>().where((f) => f.path.endsWith('.mp3')).toList();
  }
}
