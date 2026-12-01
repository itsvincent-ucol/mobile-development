part of 'widgets.dart';

class TicketCommunicationSection extends StatelessWidget {
  final List<TicketMessage> messages;
  final GlobalKey<FormState> messageFormKey;
  final TextEditingController messageController;
  final VoidCallback onSendMessage;
  final ValueChanged<String>? onDeleteMessage;
  final String? currentUserName;

  const TicketCommunicationSection({
    super.key,
    required this.messages,
    required this.messageFormKey,
    required this.messageController,
    required this.onSendMessage,
    this.onDeleteMessage,
    this.currentUserName,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Komunikasi Pelapor & Teknisi (${messages.length})',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        if (messages.isEmpty)
          const Card(
            child: ListTile(
              leading: Icon(Icons.forum_outlined),
              title: Text('Belum ada pesan koordinasi'),
            ),
          )
        else
          ...messages.map(
            (msg) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.person, size: 18),
                ),
                title: Text('${msg.senderName} (${msg.senderRoleLabel})'),
                subtitle: Text(msg.content),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      FixItFormatters.formatTime(msg.sentAt),
                    ),
                    if (onDeleteMessage != null &&
                        currentUserName == msg.senderName)
                      IconButton(
                        tooltip: 'Hapus Pesan',
                        onPressed: () => onDeleteMessage!(msg.id),
                        icon: const Icon(Icons.delete_outline, size: 18),
                      ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 8),
        Form(
          key: messageFormKey,
          child: Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: messageController,
                  decoration: const InputDecoration(
                    labelText: 'Kirim pesan koordinasi',
                    hintText: 'Tulis pembaruan singkat...',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Pesan tidak boleh kosong';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: onSendMessage,
                icon: const Icon(Icons.send),
              ),
            ],
          ),
        ),
      ],
    );
  }
}