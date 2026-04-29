import 'package:dart_tcod/dart_tcod.dart';

import 'color.dart' as color;

final class Message {
  Message(this.plainText, this.foreground);

  final String plainText;
  final TcodColor foreground;
  int count = 1;

  String get fullText {
    if (count > 1) {
      return '$plainText (x$count)';
    }
    return plainText;
  }
}

final class MessageLog {
  final messages = <Message>[];

  void addMessage(
    String text, {
    TcodColor foreground = color.white,
    bool stack = true,
  }) {
    if (stack && messages.isNotEmpty && text == messages.last.plainText) {
      messages.last.count += 1;
    } else {
      messages.add(Message(text, foreground));
    }
  }

  void render(
    TcodConsole console, {
    required int x,
    required int y,
    required int width,
    required int height,
  }) {
    renderMessages(
      console,
      x: x,
      y: y,
      width: width,
      height: height,
      messages: messages,
    );
  }

  static Iterable<String> wrap(String text, int width) {
    return _wrapText(text, width);
  }

  static void renderMessages(
    TcodConsole console, {
    required int x,
    required int y,
    required int width,
    required int height,
    required Iterable<Message> messages,
  }) {
    var yOffset = height - 1;

    for (final message in messages.toList().reversed) {
      for (final line in wrap(message.fullText, width).toList().reversed) {
        console.print(x, y + yOffset, line, foreground: message.foreground);
        yOffset -= 1;
        if (yOffset < 0) {
          return;
        }
      }
    }
  }
}

List<String> _wrapText(String text, int width) {
  if (width <= 0) {
    return const [];
  }

  final lines = <String>[];
  for (final paragraph in text.split('\n')) {
    lines.addAll(_wrapParagraph(paragraph, width));
  }
  return lines;
}

List<String> _wrapParagraph(String text, int width) {
  if (text.isEmpty) {
    return const [''];
  }

  final words = text.trim().split(RegExp(r'\s+'));
  final lines = <String>[];
  var currentLine = '';

  void flushCurrentLine() {
    if (currentLine.isNotEmpty) {
      lines.add(currentLine);
      currentLine = '';
    }
  }

  for (final word in words) {
    if (word.length > width) {
      flushCurrentLine();
      for (var start = 0; start < word.length; start += width) {
        final end = (start + width).clamp(0, word.length);
        lines.add(word.substring(start, end));
      }
      continue;
    }

    if (currentLine.isEmpty) {
      currentLine = word;
    } else if (currentLine.length + 1 + word.length <= width) {
      currentLine = '$currentLine $word';
    } else {
      flushCurrentLine();
      currentLine = word;
    }
  }

  flushCurrentLine();
  return lines;
}
