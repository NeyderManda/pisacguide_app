import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // Lo usaremos mañana
import 'dart:convert'; // Lo usaremos mañana

void main() {
  runApp(const PisacGuideApp());
}

class PisacGuideApp extends StatelessWidget {
  const PisacGuideApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PisacGuide Bot',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const ChatScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// 1. Definir la estructura de un mensaje
class ChatMessage {
  final String text;
  final bool isUser;
  ChatMessage({required this.text, required this.isUser});
}

// 2. Crear la pantalla de Chat (Stateful)
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  // El "controlador" para el campo de texto
  final TextEditingController _textController = TextEditingController();
  // La "memoria" del chat (la lista de mensajes)
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  // 3. Función para enviar el mensaje
  Future<void> _handleSubmitted(String text) async {
    if (text.isEmpty) return;

    // Limpiar el campo de texto
    _textController.clear();

    // Añadir el mensaje del USUARIO a la lista
    setState(() {
      _messages.insert(0, ChatMessage(text: text, isUser: true));
      _isLoading = true; // Mostrar indicador de "escribiendo..."
    });

    // --- ¡AQUÍ ESTÁ LA MAGIA! ---
    // Llamamos a la API (simulada por ahora)
    String responseText = await _getMockResponse(text);
    // ----------------------------

    // Añadir la respuesta del BOT a la lista
    setState(() {
      _isLoading = false; // Ocultar "escribiendo..."
      _messages.insert(0, ChatMessage(text: responseText, isUser: false));
    });
  }

  // 4. EL SIMULADOR (MOCK) - ¡SOLO PARA HOY!
  // Esto simula la API de la GPU mientras estás en casa.
  Future<String> _getMockResponse(String question) async {
    // Simula un retraso de red
    await Future.delayed(const Duration(seconds: 2));

    // Simula respuestas
    question = question.toLowerCase();
    if (question.contains("horario")) {
      return "Soy una respuesta simulada 🤖. El parque abre de 8:00 a 17:00.";
    } else if (question.contains("comer")) {
      return "Respuesta simulada 🤖: Te recomiendo 'El Inti' para comer cuy.";
    } else {
      return "Soy una respuesta simulada (mock) desde tu PC de casa.";
    }
  }

  // --- FUNCIÓN REAL (PARA MAÑANA) ---
  // Mañana, reemplazaremos _getMockResponse con esta función:
  /*
  Future<String> _getRealResponse(String question) async {
    // *** REEMPLAZA ESTA URL MAÑANA ***
    const String apiUrl = "https://TU_URL_DE_NGROK.ngrok.io/chat";

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        body: jsonEncode({'question': question}),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body)['answer'];
      } else {
        return "Error: No se pudo conectar a la API (${response.statusCode})";
      }
    } catch (e) {
      return "Error de conexión: Revisa la URL de Ngrok o el servidor.";
    }
  }
  */

  // 5. Construir la Interfaz de Usuario (UI)
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PisacGuide Bot'),
      ),
      body: Column(
        children: [
          // A. La lista de mensajes
          Flexible(
            child: ListView.builder(
              reverse: true, // El chat crece de abajo hacia arriba
              padding: const EdgeInsets.all(8.0),
              itemCount: _messages.length,
              itemBuilder: (_, int index) =>
                  _buildMessageBubble(_messages[index]),
            ),
          ),
          const Divider(height: 1.0),
          // B. El indicador de "escribiendo..."
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(strokeWidth: 2.0),
                  SizedBox(width: 8.0),
                  Text("PisacGuide está pensando..."),
                ],
              ),
            ),
          // C. La caja de texto para enviar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            decoration: BoxDecoration(color: Theme.of(context).cardColor),
            child: _buildTextComposer(),
          ),
        ],
      ),
    );
  }

  // Widget para la caja de texto
  Widget _buildTextComposer() {
    return IconTheme(
      data: IconThemeData(color: Theme.of(context).primaryColor),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8.0),
        child: Row(
          children: [
            Flexible(
              child: TextField(
                controller: _textController,
                onSubmitted: _handleSubmitted,
                decoration: const InputDecoration.collapsed(
                  hintText: "Escribe tu pregunta...",
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 4.0),
              child: IconButton(
                icon: const Icon(Icons.send),
                onPressed: () => _handleSubmitted(_textController.text),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget para cada burbuja de chat
  Widget _buildMessageBubble(ChatMessage message) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        mainAxisAlignment:
            message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          Flexible(
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
              decoration: BoxDecoration(
                color: message.isUser ? Colors.indigo[100] : Colors.grey[200],
                borderRadius: BorderRadius.circular(16.0),
              ),
              child: Text(
                message.text,
                style: const TextStyle(fontSize: 16.0),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
