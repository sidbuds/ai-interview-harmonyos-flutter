import 'package:flutter/material.dart';
import 'package:ai_interview_assistant/models/knowledge_base.dart';
import 'package:ai_interview_assistant/services/rag_chat_service.dart';
import 'package:ai_interview_assistant/services/kb_service.dart';
import 'package:ai_interview_assistant/config/app_config.dart';
import 'package:ai_interview_assistant/utils/date_utils.dart';
import 'package:ai_interview_assistant/widgets/loading_widget.dart';

class ChatMessage {
  final int id;
  final String role;
  final String content;
  final String time;

  ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.time,
  });
}

class RagChatPage extends StatefulWidget {
  const RagChatPage({super.key});

  @override
  State<RagChatPage> createState() => _RagChatPageState();
}

class _RagChatPageState extends State<RagChatPage> {
  int _sessionId = 0;
  List<ChatMessage> _messageList = [];
  final TextEditingController _chatController = TextEditingController();
  bool _isLoading = false;
  bool _isSending = false;
  List<KbDoc> _kbList = [];
  List<int> _selectedKbIds = [];
  bool _showKbSelector = false;
  String _initialQuestion = '';
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map<String, dynamic>) {
      if (args.containsKey('initialQuestion')) {
        _initialQuestion = args['initialQuestion'] as String;
        _selectedKbIds = List<int>.from(args['selectedKbIds'] ?? []);
        _loadKbList();
      } else if (args.containsKey('sessionId')) {
        _sessionId = args['sessionId'] as int;
        _loadKbList();
        _loadSessionDetail();
      }
    }
  }

  @override
  void dispose() {
    _chatController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _loadKbList() async {
    try {
      final res = await KbService.list();
      setState(() {
        _kbList = res.data.where((item) => item.vectorStatus == 'COMPLETED').toList();
      });
      if (_selectedKbIds.isNotEmpty && _initialQuestion.isNotEmpty) {
        _handleCreateSessionAndSend();
      }
    } catch (e) {
      print('加载知识库失败: $e');
    }
  }

  Future<void> _loadSessionDetail() async {
    setState(() => _isLoading = true);
    try {
      final res = await RagChatService.getDetail(_sessionId);
      final messages = <ChatMessage>[];
      for (final msg in res.data.messages) {
        messages.add(ChatMessage(
          id: msg.id,
          role: msg.type,
          content: msg.content,
          time: AppDateUtils.formatTime(msg.createdAt),
        ));
      }
      setState(() {
        _messageList = messages;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('加载失败')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleCreateSessionAndSend() async {
    if (_selectedKbIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请选择至少一个知识库')),
      );
      return;
    }

    setState(() {
      _showKbSelector = false;
      _isSending = true;
    });

    try {
      final createRes = await RagChatService.create(
        _selectedKbIds,
        title: _initialQuestion.substring(0, _initialQuestion.length > 20 ? 20 : _initialQuestion.length),
      );
      _sessionId = createRes.data.id;

      final userMsg = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch,
        role: 'user',
        content: _initialQuestion,
        time: AppDateUtils.formatTime(DateTime.now().toIso8601String()),
      );
      setState(() {
        _messageList = [..._messageList, userMsg];
      });

      final userMsgContent = _initialQuestion;
      _initialQuestion = '';

      final aiMsg = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch + 1,
        role: 'assistant',
        content: '',
        time: AppDateUtils.formatTime(DateTime.now().toIso8601String()),
      );
      setState(() {
        _messageList = [..._messageList, aiMsg];
      });

      RagChatService.sendMessage(_sessionId, userMsg.content)
          .then((_) => print('[RagChat] sendMessage completed'))
          .catchError((e) => print('[RagChat] sendMessage failed: $e'));

      bool responseReceived = false;
      for (int i = 0; i < AppConfig.ragMaxPollingAttempts; i++) {
        await Future.delayed(
          Duration(milliseconds: AppConfig.ragPollingInterval),
        );

        try {
          final detailRes = await RagChatService.getDetail(_sessionId);
          final messages = detailRes.data.messages;

          int userMsgIndex = -1;
          for (int j = messages.length - 1; j >= 0; j--) {
            if (messages[j].type == 'user' && messages[j].content == userMsgContent) {
              userMsgIndex = j;
              break;
            }
          }

          if (userMsgIndex >= 0) {
            for (int j = userMsgIndex + 1; j < messages.length; j++) {
              if (messages[j].type == 'assistant' &&
                  messages[j].content.isNotEmpty &&
                  messages[j].content.trim().isNotEmpty) {
                _updateAiMessage(aiMsg.id, messages[j].content);
                responseReceived = true;
                break;
              }
            }
          }

          if (responseReceived) break;
        } catch (e) {
          print('轮询获取回复失败: $e');
        }
      }

      if (!responseReceived) {
        _updateAiMessage(aiMsg.id, '回答生成超时，请重试。');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('发送失败')),
      );
    } finally {
      setState(() => _isSending = false);
    }
  }

  Future<void> _handleSendMessage() async {
    if (_chatController.text.trim().isEmpty || _isSending) return;

    if (_sessionId == 0) {
      setState(() => _showKbSelector = true);
      return;
    }

    final question = _chatController.text;
    _chatController.clear();

    final userMsg = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch,
      role: 'user',
      content: question,
      time: AppDateUtils.formatTime(DateTime.now().toIso8601String()),
    );
    setState(() {
      _messageList = [..._messageList, userMsg];
    });

    final aiMsg = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch + 1,
      role: 'assistant',
      content: '',
      time: AppDateUtils.formatTime(DateTime.now().toIso8601String()),
    );
    setState(() {
      _messageList = [..._messageList, aiMsg];
      _isSending = true;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

    try {
      RagChatService.sendMessage(_sessionId, question)
          .then((_) => print('[RagChat] sendMessage completed'))
          .catchError((e) => print('[RagChat] sendMessage failed: $e'));

      final userMsgContent = question;
      bool responseReceived = false;
      for (int i = 0; i < AppConfig.ragMaxPollingAttempts; i++) {
        await Future.delayed(
          Duration(milliseconds: AppConfig.ragPollingInterval),
        );

        try {
          final detailRes = await RagChatService.getDetail(_sessionId);
          final messages = detailRes.data.messages;

          int userMsgIndex = -1;
          for (int j = messages.length - 1; j >= 0; j--) {
            if (messages[j].type == 'user' && messages[j].content == userMsgContent) {
              userMsgIndex = j;
              break;
            }
          }

          if (userMsgIndex >= 0) {
            for (int j = userMsgIndex + 1; j < messages.length; j++) {
              if (messages[j].type == 'assistant' &&
                  messages[j].content.isNotEmpty &&
                  messages[j].content.trim().isNotEmpty) {
                _updateAiMessage(aiMsg.id, messages[j].content);
                responseReceived = true;
                break;
              }
            }
          }

          if (responseReceived) break;
        } catch (e) {
          print('轮询获取回复失败: $e');
        }
      }

      if (!responseReceived) {
        _updateAiMessage(aiMsg.id, '回答生成超时，请重试。');
      }
    } catch (e) {
      _updateAiMessage(aiMsg.id, '抱歉，回答生成失败，请重试。');
    } finally {
      setState(() => _isSending = false);
    }
  }

  void _updateAiMessage(int msgId, String content) {
    setState(() {
      final newList = <ChatMessage>[];
      for (final msg in _messageList) {
        if (msg.id == msgId) {
          newList.add(ChatMessage(
            id: msg.id,
            role: msg.role,
            content: content,
            time: msg.time,
          ));
        } else {
          newList.add(msg);
        }
      }
      _messageList = newList;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  bool _isKbSelected(int kbId) {
    return _selectedKbIds.contains(kbId);
  }

  void _toggleKbSelection(int kbId) {
    setState(() {
      if (_selectedKbIds.contains(kbId)) {
        _selectedKbIds.remove(kbId);
      } else {
        _selectedKbIds.add(kbId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('RAG 对话'),
      ),
      body: Column(
        children: [
          if (_showKbSelector) _buildKbSelector(),
          if (_isLoading)
            const Expanded(child: LoadingWidget(message: '加载中...'))
          else if (_messageList.isEmpty && !_showKbSelector)
            Expanded(child: _buildEmptyState())
          else
            Expanded(child: _buildMessageList()),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildKbSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '选择知识库',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (_kbList.isEmpty)
            const Text(
              '暂无可用知识库，请先上传并完成向量化',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            )
          else
            ...(_kbList.map((item) {
              final kbId = int.parse(item.id);
              return CheckboxListTile(
                title: Text(item.name),
                value: _isKbSelected(kbId),
                onChanged: (value) => _toggleKbSelection(kbId),
                controlAffinity: ListTileControlAffinity.leading,
              );
            })),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() => _showKbSelector = false),
                  child: const Text('取消'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _handleCreateSessionAndSend,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1890FF),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('开始对话'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'RAG 智能问答',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            '基于知识库的智能问答，提供精准答案',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => setState(() => _showKbSelector = true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1890FF),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
            ),
            child: const Text('选择知识库开始'),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: _messageList.length,
      itemBuilder: (context, index) {
        final message = _messageList[index];
        return _buildMessageItem(message);
      },
    );
  }

  Widget _buildMessageItem(ChatMessage message) {
    final isUser = message.role == 'user';
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment:
              isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.7,
              ),
              decoration: BoxDecoration(
                color: isUser ? const Color(0xFF1890FF) : Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                message.content.isEmpty && _isSending ? '思考中...' : message.content,
                style: TextStyle(
                  fontSize: 14,
                  color: isUser ? Colors.white : const Color(0xFF333333),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              message.time,
              style: const TextStyle(fontSize: 10, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(12),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _chatController,
              decoration: InputDecoration(
                hintText: '输入你的问题...',
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
              ),
              onSubmitted: (_) => _handleSendMessage(),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: _isSending ? null : _handleSendMessage,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1890FF),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            child: const Text('发送'),
          ),
        ],
      ),
    );
  }
}
