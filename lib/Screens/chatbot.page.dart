import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ChatbotPage extends StatefulWidget {
  const ChatbotPage({super.key});

  @override
  _ChatbotPageState createState() => _ChatbotPageState();
}

class _ChatbotPageState extends State<ChatbotPage> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> messages = [];

  // 🔑 Mets ta clé API ici :
  final String openRouterApiKey = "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";

  Future<String> sendMessageToOpenRouter(String userMessage) async {
    const url = "https://openrouter.ai/api/v1/chat/completions";

    final response = await http.post(
      Uri.parse(url),
      headers: {
        "Authorization": "Bearer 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", // ⚠️ Remplace !
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "model": "qwen/qwen-2.5-7b-instruct",
        "messages": [
          {"role": "system", "content": "Tu es un assistant utile et clair, qui répond de manière complète et concise."},
          {"role": "user", "content": userMessage}
        ]
      }),
    );
    print("STATUS = ${response.statusCode}");
    print("BODY = ${response.body}");

    final data = jsonDecode(response.body);

    return data["choices"][0]["message"]["content"];

  }

  void sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      messages.add({"role": "user", "content": text});
      _controller.clear();
    });

    final botResponse = await sendMessageToOpenRouter(text);

    setState(() {
      messages.add({"role": "assistant", "content": botResponse});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("EMSI Chatbot"),
        backgroundColor: Colors.deepPurple,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                final isUser = msg["role"] == "user";

                return Align(
                  alignment:
                  isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.pinkAccent : Colors.grey[300],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      msg["content"]!,
                      style: TextStyle(
                        color: isUser ? Colors.white : Colors.black,
                        fontSize: 16,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // ---------------------------
          // INPUT
          // ---------------------------
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: "Ask EMSI Chatbot...",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  icon: const Icon(Icons.send, size: 30, color: Colors.purple),
                  onPressed: sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}