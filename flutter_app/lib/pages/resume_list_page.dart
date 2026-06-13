import 'package:flutter/material.dart';
import 'package:ai_interview_assistant/models/resume.dart';
import 'package:ai_interview_assistant/services/resume_service.dart';
import 'package:ai_interview_assistant/utils/date_utils.dart';
import 'package:ai_interview_assistant/utils/uri_utils.dart';
import 'package:ai_interview_assistant/widgets/loading_widget.dart';
import 'package:ai_interview_assistant/widgets/empty_widget.dart';

class ResumeListPage extends StatefulWidget {
  const ResumeListPage({super.key});

  @override
  State<ResumeListPage> createState() => _ResumeListPageState();
}

class _ResumeListPageState extends State<ResumeListPage> {
  List<Resume> _resumeList = [];
  bool _isLoading = false;
  bool _showMore = false;

  @override
  void initState() {
    super.initState();
    _loadResumes();
  }

  Future<void> _loadResumes() async {
    setState(() => _isLoading = true);
    try {
      final res = await ResumeService.getList();
      setState(() {
        _resumeList = res.data;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('简历加载失败')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  List<Resume> _getDisplayList() {
    return _showMore ? _resumeList : _resumeList.take(10).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('简历库'),
        actions: [
          TextButton(
            onPressed: _loadResumes,
            child: const Text(
              '刷新',
              style: TextStyle(color: Color(0xFF1890FF)),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const LoadingWidget(message: '加载中...')
          : _resumeList.isEmpty
              ? const EmptyWidget(message: '暂无简历')
              : ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: _getDisplayList().length +
                      (_resumeList.length > 10 && !_showMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == _getDisplayList().length) {
                      return TextButton(
                        onPressed: () => setState(() => _showMore = true),
                        child: const Text('查看更多'),
                      );
                    }
                    final item = _getDisplayList()[index];
                    return _buildResumeItem(item);
                  },
                ),
    );
  }

  Widget _buildResumeItem(Resume item) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: ListTile(
        title: Text(
          UriUtils.safeDecode(item.filename),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Color(0xFF333333),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Row(
          children: [
            Text(
              item.latestScore > 0 ? '评分: ${item.latestScore}' : '待分析',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(width: 8),
            Text(
              AppDateUtils.formatDateShort(item.uploadedAt),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: () {
          Navigator.pushNamed(
            context,
            '/resume-detail',
            arguments: item.id,
          );
        },
      ),
    );
  }
}
