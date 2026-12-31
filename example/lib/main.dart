import 'package:animated_toast/animated_toast.dart';
// The example keeps this import, which Flutter 3.47 deprecated, so that it runs
// on every Flutter version that the package supports. In an app that requires
// Flutter 3.47 or later, use package:material_ui/material_ui.dart instead.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

final navigatorKey = GlobalKey<NavigatorState>();

void main() {
  configureToasts();
  runApp(const MyApp());
}

/// Sets what all the toasts of the app share.
void configureToasts() {
  AnimatedToast.configure(
    AnimatedToastConfig(
      navigatorKey: navigatorKey,
      maxVisible: 3,
      behavior: const AnimatedToastBehavior(pauseOnInteraction: true),
      theme: const AnimatedToastTheme(
        style: AnimatedToastStyle(
          maxWidth: 420,
          subtitleMaxLines: 4,
          titleStyle: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      home: Scaffold(
        appBar: AppBar(title: const Text('animated_toast')),
        body: const ExampleScreen(),
      ),
    );
  }
}

class ExampleScreen extends StatelessWidget {
  const ExampleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final examples = <String, VoidCallback>{
      'Upload a photo': () => followUpload(fails: false),
      'Upload a photo that fails': () => followUpload(fails: true),
      'Three messages in a row': showQueue,
      'Delete with undo': showUndo,
      'Update a message': showProgress,
      'A design of your own': showIncomingCall,
      'Custom colors, from the bottom': showCustomColors,
      'Close all': AnimatedToast.dismissAll,
    };

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          spacing: 12,
          children: [
            for (final MapEntry(key: label, value: onPressed)
                in examples.entries)
              ElevatedButton(onPressed: onPressed, child: Text(label)),
          ],
        ),
      ),
    );
  }
}

const _shortly = AnimatedToastDuration(
  begin: Duration(milliseconds: 300),
  displayDuration: Duration(seconds: 3),
);

void followUpload({required bool fails}) {
  final upload = Future<String>.delayed(
    const Duration(seconds: 2),
    () => fails ? throw Exception('No connection') : 'beach.jpg',
  );
  AnimatedToast.task(
    upload,
    success:
        (name) => MessageData(
          title: 'Photo uploaded',
          subtitle: '$name is in the album.',
        ),
    error:
        (_) => const MessageData(
          title: 'The upload failed',
          subtitle: 'Check your connection and try again.',
        ),
    errorAction:
        (_) => AnimatedToastAction(
          label: 'Retry',
          onPressed: () => followUpload(fails: false),
        ),
  );
}

void showQueue() {
  for (final (type, title) in [
    (AnimatedToastType.success, 'Profile saved'),
    (AnimatedToastType.warning, 'Your plan ends tomorrow'),
    (AnimatedToastType.info, 'There is a new version'),
  ]) {
    AnimatedToast.show(
      type: type,
      messageData: MessageData(title: title),
      duration: _shortly,
    );
  }
}

void showUndo() {
  AnimatedToast.show(
    type: AnimatedToastType.success,
    messageData: const MessageData(title: 'Message deleted'),
    duration: _shortly,
    action: AnimatedToastAction(
      label: 'Undo',
      onPressed:
          () => AnimatedToast.show(
            type: AnimatedToastType.info,
            messageData: const MessageData(title: 'Message restored'),
            duration: _shortly,
          ),
    ),
  );
}

Future<void> showProgress() async {
  const total = 3;
  final toast = AnimatedToast.show(
    type: AnimatedToastType.loading,
    messageData: const MessageData(title: 'Uploading 1 of $total'),
  );
  for (var i = 2; i <= total; i++) {
    await Future<void>.delayed(const Duration(seconds: 1));
    toast.update(messageData: MessageData(title: 'Uploading $i of $total'));
  }
  await Future<void>.delayed(const Duration(seconds: 1));
  toast.update(
    type: AnimatedToastType.success,
    messageData: const MessageData(title: 'All uploaded'),
    displayDuration: const Duration(seconds: 2),
  );
}

void showIncomingCall() {
  AnimatedToast.custom(
    behavior: const AnimatedToastBehavior(tapToDismiss: false),
    builder:
        (context, phase, toast) => IncomingCall(
          isOpen: phase != AnimatedToastPhase.collapsed,
          onEnd: toast.dismiss,
        ),
  );
}

void showCustomColors() {
  const white = TextStyle(color: Colors.white);
  AnimatedToast.show(
    messageData: const MessageData(
      title: 'New message',
      titleStyle: white,
      subtitle: 'Ana: see you at eight.',
      subtitleStyle: white,
    ),
    duration: _shortly,
    position: const AnimatedToastPosition(top: false),
    style: const AnimatedToastStyle(
      boxDecoration: AnimatedToastBoxDecoration(
        initialBackgroundColor: Colors.blue,
        finalBackgroundColor: Colors.deepPurple,
      ),
      leadingData: AnimatedToastLeadingData(
        widget: Icon(Icons.chat_bubble, color: Colors.white),
      ),
    ),
  );
}

/// A toast that shares nothing with the default design.
class IncomingCall extends StatelessWidget {
  const IncomingCall({super.key, required this.isOpen, required this.onEnd});

  final bool isOpen;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      width: isOpen ? 300 : 64,
      height: 64,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(32),
      ),
      child: OverflowBox(
        alignment: Alignment.centerLeft,
        minWidth: 300,
        maxWidth: 300,
        child: Row(
          children: [
            const SizedBox(
              width: 64,
              child: Icon(Icons.person, color: Colors.white),
            ),
            const Expanded(
              child: Text('Ana', style: TextStyle(color: Colors.white)),
            ),
            for (final (icon, color) in [
              (Icons.call_end, Colors.red),
              (Icons.call, Colors.green),
            ])
              GestureDetector(
                onTap: onEnd,
                child: Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: color,
                    child: Icon(icon, color: Colors.white, size: 20),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
