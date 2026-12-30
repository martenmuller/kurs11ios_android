    socket.onConnect((_) {
      print('Connected: ${socket.id}');
    });

    socket.on('chatMessage', (data) {
      setState(() {
        messages.add(data.toString());
      });
    });

    socket.onDisconnect((_) {
      print('Disconnected');
    });

    socket.onConnectError((error) {
      print('Connection error: $error');
    });

    socket.connect();
  }

  void sendMessage() {
    if (_controller.text.trim().isNotEmpty) {
      socket.emit('chatMessage', _controller.text.trim());
      _controller.clear();
    }
  }

  @override
  void dispose() {
    socket.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('WebSocket Chat')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: messages.length,
              itemBuilder: (context, index) {
                return ListTile(title: Text(messages[index]));
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Send a message...',
                    ),
                    onSubmitted: (_) => sendMessage(),
                  ),
                ),

                IconButton(
                  icon: const Icon(Icons.send),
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
