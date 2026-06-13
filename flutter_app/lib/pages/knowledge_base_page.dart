import 'package:flutter/material.dart';
import 'package:ai_interview_assistant/models/knowledge_base.dart';
import 'package:ai_interview_assistant/services/kb_service.dart';
import 'package:ai_interview_assistant/services/file_picker_service.dart';
import 'package:ai_interview_assistant/utils/date_utils.dart';
import 'package:ai_interview_assistant/utils/score_utils.dart';
import 'package:ai_interview_assistant/widgets/loading_widget.dart';
import 'package:ai_interview_assistant/widgets/empty_widget.dart';

class KnowledgeBasePage extends StatefulWidget {
  const KnowledgeBasePage({super.key});

  @override
  State<KnowledgeBasePage> createState() => _KnowledgeBasePageState();
}

class _KnowledgeBasePageState extends State<KnowledgeBasePage> {
  List<KbDoc> _kbList = [];
  bool _isLoading = false;
  String _sortBy = 'uploadedAt';
  String? _vectorStatusFilter;

  @override
  void initState() {
    super.initState();
    _loadKbList();
  }

  Future<void> _loadKbList() async {
    setState(() => _isLoading = true);
    try {
      final res = await KbService.list(
        sortBy: _sortBy,
        vectorStatus: _vectorStatusFilter,
      );
      setState(() => _kbList = res.data);
    } catch (e) {
      _showSnack('加载知识库失败');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleUpload() async {
    try {
      final filePath = await filePickerService.pickDocument();
      if (filePath == null) return;

      setState(() => _isLoading = true);
      await KbService.upload(filePath);
      _showSnack('知识库上传成功，正在向量化处理');
      await _loadKbList();
    } catch (e) {
      _showSnack('知识库上传失败');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleDelete(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: const Text('确定要删除这个知识库吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;
    try {
      await KbService.delete(id);
      _showSnack('删除成功');
      await _loadKbList();
    } catch (e) {
      _showSnack('删除失败');
    }
  }

  Future<void> _handleRevectorize(int id) async {
    try {
      await KbService.revectorize(id);
      _showSnack('重新向量化中');
      await _loadKbList();
    } catch (e) {
      _showSnack('重新向量化失败');
    }
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _getFileIcon(String contentType) {
    if (contentType.contains('pdf')) return 'PDF';
    if (contentType.contains('word') || contentType.contains('doc')) {
      return 'DOC';
    }
    if (contentType.contains('text')) return 'TXT';
    return 'FILE';
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('知识库管理'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            onSelected: (value) {
              setState(() => _sortBy = value);
              _loadKbList();
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'uploadedAt', child: Text('按上传时间')),
              PopupMenuItem(value: 'name', child: Text('按名称')),
              PopupMenuItem(value: 'fileSize', child: Text('按大小')),
            ],
          ),
          PopupMenuButton<String?>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() => _vectorStatusFilter = value);
              _loadKbList();
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: null, child: Text('全部状态')),
              PopupMenuItem(value: 'COMPLETED', child: Text('已完成')),
              PopupMenuItem(value: 'PROCESSING', child: Text('处理中')),
              PopupMenuItem(value: 'PENDING', child: Text('待处理')),
              PopupMenuItem(value: 'FAILED', child: Text('失败')),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const LoadingWidget(message: '加载中...')
          : _kbList.isEmpty
              ? EmptyWidget(message: '暂无知识库', onRetry: _loadKbList)
              : RefreshIndicator(
                  onRefresh: _loadKbList,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: _kbList.length,
                    itemBuilder: (context, index) => _buildKbItem(_kbList[index]),
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _handleUpload,
        backgroundColor: const Color(0xFF1890FF),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildKbItem(KbDoc item) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE6F7FF),
          child: Text(
            _getFileIcon(item.contentType),
            style: const TextStyle(fontSize: 10, color: Color(0xFF1890FF)),
          ),
        ),
        title: Text(
          item.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _StatusChip(status: item.vectorStatus),
                Text(
                  _formatFileSize(item.fileSize),
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Text(
                  '${item.chunkCount} 个分块',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '上传于 ${AppDateUtils.formatDate(item.uploadedAt)}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'revectorize') {
              _handleRevectorize(int.parse(item.id));
            } else if (value == 'delete') {
              _handleDelete(int.parse(item.id));
            }
          },
          itemBuilder: (context) => [
            if (item.vectorStatus == 'FAILED' || item.vectorStatus == 'COMPLETED')
              const PopupMenuItem(
                value: 'revectorize',
                child: Text('重新向量化'),
              ),
            const PopupMenuItem(
              value: 'delete',
              child: Text('删除', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = ScoreUtils.getStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        ScoreUtils.getStatusText(status),
        style: TextStyle(fontSize: 10, color: color),
      ),
    );
  }
}
