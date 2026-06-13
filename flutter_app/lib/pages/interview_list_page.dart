import 'package:flutter/material.dart';
import 'package:ai_interview_assistant/models/resume.dart';
import 'package:ai_interview_assistant/services/resume_service.dart';
import 'package:ai_interview_assistant/utils/date_utils.dart';
import 'package:ai_interview_assistant/utils/score_utils.dart';
import 'package:ai_interview_assistant/widgets/loading_widget.dart';
import 'package:ai_interview_assistant/widgets/empty_widget.dart';
import 'package:ai_interview_assistant/utils/uri_utils.dart';

class InterviewListPage extends StatefulWidget {
  const InterviewListPage({super.key});

  @override
  State<InterviewListPage> createState() => _InterviewListPageState();
}

class _InterviewListPageState extends State<InterviewListPage> {
  List<InterviewItem> _interviewList = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadInterviews();
  }

  Future<void> _loadInterviews() async {
    setState(() => _isLoading = true);
    try {
      final resumeRes = await ResumeService.getList();
      final resumes = resumeRes.data;
      final allInterviews = <InterviewItem>[];
      for (final resume in resumes) {
        try {
          final detailRes = await ResumeService.getDetail(resume.id);
          for (final interview in detailRes.data.interviews) {
            allInterviews.add(
              InterviewItem(
                id: interview.id,
                sessionId: interview.sessionId,
                totalQuestions: interview.totalQuestions,
                status: interview.status,
                evaluateStatus: interview.evaluateStatus,
                overallScore: interview.overallScore,
                createdAt: interview.createdAt,
                completedAt: interview.completedAt,
                resumeFilename: UriUtils.safeDecode(resume.filename),
              ),
            );
          }
        } catch (_) {
          // 单条简历加载失败不影响整体
        }
      }
      allInterviews.sort(
        (a, b) => DateTime.parse(b.createdAt).compareTo(DateTime.parse(a.createdAt)),
      );
      if (mounted) setState(() => _interviewList = allInterviews);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('加载面试记录失败')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('面试记录'),
        actions: [
          TextButton(
            onPressed: _loadInterviews,
            child: const Text(
              '刷新',
              style: TextStyle(color: Color(0xFF1890FF)),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const LoadingWidget(message: '加载中...')
          : _interviewList.isEmpty
              ? const EmptyWidget(message: '暂无面试记录')
              : ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: _interviewList.length,
                  itemBuilder: (context, index) =>
                      _buildInterviewItem(_interviewList[index]),
                ),
    );
  }

  Widget _buildInterviewItem(InterviewItem item) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: ListTile(
        title: Row(
          children: [
            Text(
              '面试 #${item.id}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Color(0xFF333333),
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: ScoreUtils.getStatusColor(item.status).withOpacity(0.15),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                ScoreUtils.getStatusText(item.status),
                style: TextStyle(
                  fontSize: 12,
                  color: ScoreUtils.getStatusColor(item.status),
                ),
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.resumeFilename != null && item.resumeFilename!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '简历: ${item.resumeFilename}',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF666666)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            const SizedBox(height: 4),
            Row(
              children: [
                Text(
                  '${item.totalQuestions}题',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(width: 12),
                Text(
                  AppDateUtils.formatDate(item.createdAt),
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                if (item.overallScore > 0) ...[
                  const SizedBox(width: 12),
                  Text(
                    '评分: ${item.overallScore}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF1890FF),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: () {
          if (item.status == 'EVALUATED' || item.status == 'COMPLETED') {
            Navigator.pushNamed(
              context,
              '/interview-report',
              arguments: item.sessionId,
            );
          } else if (item.status == 'IN_PROGRESS') {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('报告生成中，请稍后查看')),
            );
          }
        },
      ),
    );
  }
}
