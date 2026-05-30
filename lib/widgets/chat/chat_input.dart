import 'package:flutter/material.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';

class ChatInput extends StatefulWidget {
  final void Function(String text) onSend;
  final bool canSend; // <-- NEW

  const ChatInput({
    super.key,
    required this.onSend,
    this.canSend = true, // default to true
  });

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  bool _isTyping = false;
  bool _showEmojiPicker = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    final typing = _controller.text.trim().isNotEmpty;
    if (typing != _isTyping) setState(() => _isTyping = typing);
  }

  void _toggleEmojiPicker() {
    if (_showEmojiPicker) {
      _focusNode.requestFocus();
    } else {
      _focusNode.unfocus();
    }
    setState(() => _showEmojiPicker = !_showEmojiPicker);
  }

  void _handleSend() {
    final text = _controller.text.trim();
    if (text.isEmpty || !widget.canSend) return; // Respect canSend

    widget.onSend(text);
    _controller.clear();
    setState(() => _isTyping = false);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SafeArea(
          minimum: const EdgeInsets.only(bottom: 8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              border: Border(
                top: BorderSide(
                  color: theme.dividerColor.withValues(alpha: 0.1),
                ),
              ),
            ),
            child: Row(
              children: [
                // Emoji button
                IconButton(
                  icon: const Icon(Icons.emoji_emotions_outlined, size: 26),
                  splashRadius: 22,
                  onPressed: _toggleEmojiPicker,
                ),

                // Input field with attach
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          blurRadius: 4,
                          color: Colors.black.withValues(alpha: 0.03),
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () {},
                          icon: const Icon(Icons.attach_file_rounded, size: 22),
                          splashRadius: 20,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            focusNode: _focusNode,
                            maxLines: null,
                            keyboardType: TextInputType.multiline,
                            style: theme.textTheme.bodyMedium,
                            decoration: const InputDecoration(
                              hintText: "Message",
                              border: InputBorder.none,
                              isCollapsed: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                GestureDetector(
                  onTap: _isTyping && widget.canSend ? _handleSend : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: 44,
                    width: 44,
                    decoration: BoxDecoration(
                      color: widget.canSend
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurface.withValues(alpha: 0.3),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _isTyping ? Icons.send : Icons.mic,
                      color: theme.colorScheme.onPrimary,
                      size: 22,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Emoji picker panel
        if (_showEmojiPicker)
          SizedBox(
            height: 260,
            child: EmojiPicker(
              textEditingController: _controller,
              config: Config(
                emojiViewConfig: EmojiViewConfig(columns: 7, emojiSizeMax: 32),
                categoryViewConfig: CategoryViewConfig(
                  indicatorColor: theme.colorScheme.primary,
                  iconColorSelected: theme.colorScheme.primary,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
