import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:ai_interview_assistant/config/app_config.dart';

class FilePickerService {
  static final FilePickerService _instance = FilePickerService._internal();
  factory FilePickerService() => _instance;
  FilePickerService._internal();

  static const MethodChannel _ohosChannel =
      MethodChannel('com.example.ai_interview_assistant/file_picker');

  Future<String?> pickDocument() async {
    try {
      if (Platform.isOhos) {
        return await _pickDocumentOhos();
      }
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: AppConfig.supportedFileTypes,
        allowMultiple: false,
      );
      if (result == null || result.files.isEmpty) return null;
      return result.files.first.path;
    } catch (e) {
      print('文件选择失败: $e');
      return null;
    }
  }

  Future<List<String>> pickMultipleDocuments({int? maxCount}) async {
    try {
      if (Platform.isOhos) {
        return await _pickMultipleDocumentsOhos(maxCount: maxCount);
      }
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: AppConfig.supportedFileTypes,
        allowMultiple: true,
      );
      if (result == null || result.files.isEmpty) return [];
      final paths = <String>[];
      for (final file in result.files) {
        if (file.path != null) paths.add(file.path!);
        if (maxCount != null && paths.length >= maxCount) break;
      }
      return paths;
    } catch (e) {
      print('文件选择失败: $e');
      return [];
    }
  }

  Future<String?> _pickDocumentOhos() async {
    try {
      final result = await _ohosChannel.invokeMethod<String>(
        'pickDocument',
        {'allowedExtensions': AppConfig.supportedFileTypes},
      );
      return result;
    } catch (e) {
      print('鸿蒙文件选择失败: $e');
      return null;
    }
  }

  Future<List<String>> _pickMultipleDocumentsOhos({int? maxCount}) async {
    try {
      final result = await _ohosChannel.invokeMethod<List>(
        'pickMultipleDocuments',
        {
          'allowedExtensions': AppConfig.supportedFileTypes,
          'maxCount': maxCount,
        },
      );
      if (result == null || result.isEmpty) return [];
      return result.cast<String>();
    } catch (e) {
      print('鸿蒙文件选择失败: $e');
      return [];
    }
  }

  bool isValidFileType(String filePath) {
    final extension = filePath.split('.').last.toLowerCase();
    return AppConfig.supportedFileTypes.contains(extension);
  }

  bool isValidFileSize(int fileSize) {
    return fileSize <= AppConfig.maxFileSize;
  }

  String getFileExtension(String filePath) {
    return filePath.split('.').last.toLowerCase();
  }

  String getFileName(String filePath) {
    return filePath.split(Platform.pathSeparator).last;
  }
}

final filePickerService = FilePickerService();