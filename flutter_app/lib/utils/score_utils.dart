import 'package:flutter/material.dart';

class ScoreUtils {
  static Color getScoreColor(int score) {
    if (score >= 80) return const Color(0xFF52C41A);
    if (score >= 60) return const Color(0xFFFAAD14);
    return const Color(0xFFFF4D4F);
  }

  static String getScoreLevel(int score) {
    if (score >= 90) return '优秀';
    if (score >= 80) return '良好';
    if (score >= 60) return '及格';
    return '待提升';
  }

  static Color getStatusColor(String status) {
    switch (status) {
      case 'COMPLETED':
      case 'EVALUATED':
        return const Color(0xFF52C41A);
      case 'PROCESSING':
      case 'IN_PROGRESS':
        return const Color(0xFF1890FF);
      case 'PENDING':
      case 'CREATED':
        return const Color(0xFFFAAD14);
      case 'FAILED':
        return const Color(0xFFFF4D4F);
      default:
        return Colors.grey;
    }
  }

  static String getStatusText(String status) {
    switch (status) {
      case 'COMPLETED':
        return '已完成';
      case 'PROCESSING':
        return '处理中';
      case 'PENDING':
        return '待处理';
      case 'FAILED':
        return '失败';
      case 'EVALUATED':
        return '已评估';
      case 'IN_PROGRESS':
        return '进行中';
      case 'CREATED':
        return '已创建';
      default:
        return status;
    }
  }
}
