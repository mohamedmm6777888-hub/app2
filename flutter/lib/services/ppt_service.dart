import 'dart:convert';
import 'dart:io';
import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

class PptService {
  static final PptService _instance = PptService._();
  factory PptService() => _instance;
  PptService._();

  /// 从PPTX文件路径中提取文本内容
  String extractTextFromPptx(String filePath) {
    try {
      final file = File(filePath);
      final bytes = file.readAsBytesSync();
      return extractTextFromBytes(bytes);
    } catch (e) {
      return '读取文件失败: $e';
    }
  }

  /// 从内存中的PPTX字节中提取文本
  String extractTextFromBytes(List<int> bytes) {
    try {
      final archive = ZipDecoder().decodeBytes(bytes);
      final textParts = <String>[];

      // PPTX中幻灯片XML位于 ppt/slides/slideN.xml
      for (final entry in archive) {
        if (entry.name.startsWith('ppt/slides/slide') && entry.name.endsWith('.xml')) {
          final xmlContent = entry.content as String;
          final doc = XmlDocument.parse(xmlContent);
          // 提取所有文本节点
          final texts = doc.findAllElements('t').map((e) => e.innerText).where((t) => t.trim().isNotEmpty);
          if (texts.isNotEmpty) {
            textParts.add(texts.join(' '));
          }
        }
      }
      return textParts.join('\n\n');
    } catch (e) {
      return '';
    }
  }

  /// 检查文件是否为有效的PPTX
  bool isValidPptx(String filePath) {
    try {
      final file = File(filePath);
      final bytes = file.readAsBytesSync();
      // PPTX以PK开头（ZIP文件格式）
      return bytes.length > 4 && bytes[0] == 0x50 && bytes[1] == 0x4B;
    } catch (_) {
      return false;
    }
  }
}

/// 用于Web平台的PPTX解析（使用JS interop）
/// 注意：Web端需要另外的解析方式，此代码为跨平台占位
class PptxTextExtractor {
  static String extractText(List<int> bytes) {
    return PptService().extractTextFromBytes(bytes);
  }
}