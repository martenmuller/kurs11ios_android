    socket.onConnect((_) {
      debugPrint('Connected: ${socket.id}');
    });

    socket.on('chatMessage', (data) {
      if (!mounted) return;

      setState(() {
        messages.add(data.toString());
      });
    });

    socket.onDisconnect((_) {
      debugPrint('Disconnected');
    });

    socket.onConnectError((error) {
      debugPrint('Connection error: $error');
    });

    socket.connect();
  }

  void sendMessage() {
    final message = _controller.text.trim();

    if (message.isNotEmpty && socket.connected) {
      socket.emit('chatMessage', message);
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
      appBar: AppBar(title: const Text('Socket.IO Chat')),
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
