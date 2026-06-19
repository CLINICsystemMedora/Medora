import 'dart:convert';
import 'package:appointment2/constant/app-color/app-color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:http/http.dart' as http;

const Map<String, Map<String, String>> _categoryDoctors = {
  'Cardiology':       {'id': '13057492-d370-46f9-e7d1-08de70d7049d', 'name': 'Youssef Zydan'},
  'Neurology':        {'id': 'e98b4519-6897-4117-e7d4-08de70d7049d', 'name': 'Mona Ahmed'},
  'Dentistry':        {'id': '6882e4f1-dc30-4e13-e7d0-08de70d7049d', 'name': 'Karim Yaser'},
  'Pulmonology':      {'id': '80d32f99-4d6d-4673-e7d2-08de70d7049d', 'name': 'Sara Karam'},
  'Gastroenterology': {'id': '48a70837-ef25-469c-e7d5-08de70d7049d', 'name': 'Laila Mohamed'},
  'Laboratory':       {'id': '4b692fbf-c9c4-4d0f-e7d6-08de70d7049d', 'name': 'Wael Ahmed'},
  'Vaccinology':      {'id': '1081d6aa-bf2f-42fa-e7d7-08de70d7049d', 'name': 'Nora Hany'},
  'General':          {'id': '06fd0f76-7456-4b7d-aadd-0e13a1acbe3a', 'name': 'Tamer Wael'},
};

Map<String, String>? _detectDoctor(String botText) {
  final text = botText.toLowerCase();

  if (text.contains('cardiology') || text.contains('heart')) {
    return _categoryDoctors['Cardiology'];
  } else if (text.contains('neurology') || text.contains('neuron') || text.contains('nervous')) {
    return _categoryDoctors['Neurology'];
  } else if (text.contains('dentistry') || text.contains('dental') || text.contains('teeth')) {
    return _categoryDoctors['Dentistry'];
  } else if (text.contains('pulmonology') || text.contains('lung') || text.contains('respiratory')) {
    return _categoryDoctors['Pulmonology'];
  } else if (text.contains('gastroenterology') || text.contains('digestive') || text.contains('stomach')) {
    return _categoryDoctors['Gastroenterology'];
  } else if (text.contains('laboratory') || text.contains('lab')) {
    return _categoryDoctors['Laboratory'];
  } else if (text.contains('vaccinology') || text.contains('vaccine') || text.contains('vaccination')) {
    return _categoryDoctors['Vaccinology'];
  } else if (text.contains('general')) {
    return _categoryDoctors['General'];
  }

  return null;
}

class ChatBotTab extends StatefulWidget {
  const ChatBotTab({super.key});

  @override
  State<ChatBotTab> createState() => _ChatBotTabState();
}

class _ChatBotTabState extends State<ChatBotTab> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  static  String? _groqApiKey = dotenv.env['GROQ_API_KEY'];
  static const String _groqUrl =
      'https://api.groq.com/openai/v1/chatgit add ./completions';

  static const String _systemPrompt = '''
You are a smart and specialized medical assistant. Your job is to:
1. Receive the patient's symptoms in English.
2. Analyze the symptoms accurately.
3. Identify the appropriate medical specialty (e.g., Cardiology, Dentistry, Neurology, Pulmonology, Gastroenterology, Laboratory, Vaccinology, General).
4. Briefly explain why you chose this specialty.
5. Warn if the symptoms require an emergency visit.

Important rules:
- Always reply in clear and friendly English.
- Do NOT diagnose diseases definitively — only guide the patient to the right specialist.
- If symptoms are unclear, ask for more details.
- At the end of every reply, write: "🏥 Recommended Specialty: [specialty name]"
''';

  final List<Map<String, String?>> messages = [];
  final List<Map<String, String>> _conversationHistory = [];
  bool isLoading = false;

  Future<String> _sendToGroq(String userMessage) async {
    _conversationHistory.add({"role": "user", "content": userMessage});

    try {
      final response = await http.post(
        Uri.parse(_groqUrl),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $_groqApiKey",
        },
        body: jsonEncode({
          "model": "llama-3.3-70b-versatile",
          "max_tokens": 1024,
          "temperature": 0.7,
          "messages": [
            {"role": "system", "content": _systemPrompt},
            ..._conversationHistory,
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final botReply = data["choices"][0]["message"]["content"] as String;
        _conversationHistory.add({"role": "assistant", "content": botReply});
        return botReply;
      } else {
        _conversationHistory.removeLast();
        final errorData = jsonDecode(response.body);
        final errorMsg =
            errorData['error']?['message'] ?? 'Error ${response.statusCode}';
        return "❌ Connection error: $errorMsg";
      }
    } catch (e) {
      _conversationHistory.removeLast();
      return "❌ Could not reach the server. Please check your internet connection.";
    }
  }

  void _sendMessage(AppLocalizations l10n) async {
    final text = _controller.text.trim();
    if (text.isEmpty || isLoading) return;

    setState(() {
      messages.add({"role": "user", "text": text});
      isLoading = true;
    });
    _controller.clear();
    _scrollToBottom();

    final botReply = await _sendToGroq(text);
    final doctor = _detectDoctor(botReply);

    setState(() {
      messages.add({
        "role": "bot",
        "text": botReply,
        "doctorId": doctor?['id'],
        "doctorName": doctor?['name'],
      });
      isLoading = false;
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _clearChat() {
    setState(() {
      messages.clear();
      _conversationHistory.clear();
    });
  }

  Widget _buildMessage(Map<String, String?> msg) {
    final bool isUser = msg["role"] == "user";

    if (isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.78,
          ),
          decoration: BoxDecoration(
            color: AppColor.black,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
              bottomLeft: Radius.circular(16),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            msg["text"]!,
            style: const TextStyle(
                color: Colors.white, fontSize: 14.5, height: 1.6),
          ),
        ),
      );
    }

    // Bot message
    final doctorId = msg["doctorId"];
    final doctorName = msg["doctorName"];

    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bot text bubble
            Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.78,
              ),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                msg["text"]!,
                style: const TextStyle(
                    color: Colors.black87, fontSize: 14.5, height: 1.6),
              ),
            ),

            const SizedBox(height: 8),

            // Doctor button or clarification message
            if (doctorId != null)
              GestureDetector(
                onTap: () => Navigator.pushNamed(
                  context,
                  'dr.detals',
                  arguments: doctorId,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColor.black,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.12),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.person_rounded,
                          color: Colors.white, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'Go to Dr. $doctorName',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.arrow_forward_ios_rounded,
                          color: Colors.white, size: 12),
                    ],
                  ),
                ),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.info_outline_rounded,
                        color: Colors.orange.shade700, size: 16),
                    const SizedBox(width: 8),
                    const Flexible(
                      child: Text(
                        'Please describe your symptoms in more detail so we can find the right doctor for you.',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF7A4500),
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeScreen(AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColor.black.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.health_and_safety_outlined,
                  size: 56, color: AppColor.black),
            ),
            const SizedBox(height: 20),
            const Text(
              'AI Medical Assistant',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            const Text(
              'Describe your symptoms and we will guide you to the right specialist.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey, height: 1.6),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                'Chest pain',
                'Knee pain',
                'Headache and fever',
                'Weak vision',
              ].map((example) {
                return GestureDetector(
                  onTap: () => _controller.text = example,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(20),
                      color: Colors.grey.shade50,
                    ),
                    child: Text(example,
                        style: const TextStyle(fontSize: 13)),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
              bottomRight: Radius.circular(16),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 16,
                width: 16,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.grey.shade500),
              ),
              const SizedBox(width: 8),
              Text('Analyzing symptoms...',
                  style: TextStyle(
                      color: Colors.grey.shade600, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.health_and_safety, color: Colors.white, size: 22),
            SizedBox(width: 8),
            Text('AI Medical Assistant',
                style: TextStyle(color: Colors.white, fontSize: 18)),
          ],
        ),
        backgroundColor: AppColor.black,
        elevation: 0,
        actions: [
          if (messages.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              tooltip: 'New conversation',
              onPressed: _clearChat,
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? _buildWelcomeScreen(l10n)
                : ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.only(top: 12, bottom: 8),
              itemCount: messages.length,
              itemBuilder: (context, index) =>
                  _buildMessage(messages[index]),
            ),
          ),
          if (isLoading) _buildTypingIndicator(),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade200,
                  blurRadius: 8,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    maxLines: null,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(l10n),
                    decoration: InputDecoration(
                      hintText: 'Describe your symptoms...',
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide:
                        BorderSide(color: AppColor.black, width: 1.5),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => _sendMessage(l10n),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: isLoading
                          ? Colors.grey.shade400
                          : AppColor.black,
                      shape: BoxShape.circle,
                    ),
                    child: isLoading
                        ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.5, color: Colors.white))
                        : const Icon(Icons.send,
                        color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}