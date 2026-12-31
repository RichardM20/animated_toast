import 'package:animated_toast/animated_toast.dart';
// The example keeps this import, which Flutter 3.47 deprecated, so that it runs
// on every Flutter version that the package supports. In an app that requires
// Flutter 3.47 or later, use package:material_ui/material_ui.dart instead.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: Text('Animated Toast Examples')),
        body: ToastExampleScreen(),
      ),
    );
  }
}

class ToastExampleScreen extends StatelessWidget {
  const ToastExampleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        spacing: 12,
        mainAxisSize: MainAxisSize.min,
        children: [
          ElevatedButton(
            onPressed: () => showAutocloseToast(context),
            child: Text('Show auto close Toast'),
          ),
          ElevatedButton(
            onPressed: () => showToastWithTwoColors(context),
            child: Text('Show with two colors'),
          ),

          ElevatedButton(
            onPressed: () => showRightToast(context),
            child: Text('Show from right'),
          ),

          ElevatedButton(
            onPressed: () => showToastWithSimpleAnimation(context),
            child: Text('Show without expanding'),
          ),

          ElevatedButton(
            onPressed: () => showToastUntilDone(context),
            child: Text('Show until a task is done'),
          ),
        ],
      ),
    );
  }
}

void showToastWithSimpleAnimation(BuildContext context) {
  AnimatedToast.show(
    context: context,
    expandAnimation: false,
    messageData: MessageData(
      title: 'Success!',
      subtitle: 'This is an auto close toast.',
    ),
    style: AnimatedToastStyle(
      leadingData: AnimatedToastLeadingData(withoutIcon: true),
    ),
    animationAlignment: AnimatedToastStartOf.left,
    duration: AnimatedToastDuration(
      begin: Duration(milliseconds: 450),
      displayDuration: Duration(seconds: 1),
    ),
  );
}

Future<void> showToastUntilDone(BuildContext context) async {
  final toast = AnimatedToast.show(
    context: context,
    messageData: MessageData(title: 'Uploading...'),
  );
  await Future<void>.delayed(const Duration(seconds: 3));
  toast.dismiss();
}

void showAutocloseToast(BuildContext context) {
  AnimatedToast.show(
    context: context,
    messageData: MessageData(
      title: 'Success!',
      subtitle: 'This is an auto close toast.',
    ),
    style: AnimatedToastStyle(
      boxDecoration: AnimatedToastBoxDecoration(color: Colors.white),
    ),
    duration: AnimatedToastDuration(
      begin: Duration(milliseconds: 600),
      displayDuration: Duration(seconds: 1),
    ),
  );
}

void showToastWithTwoColors(BuildContext context) {
  AnimatedToast.show(
    context: context,
    messageData: MessageData(
      title: 'Success',
      titleStyle: TextStyle(color: Colors.white),
      subtitle: 'With two colors',
      subtitleStyle: TextStyle(color: Colors.white),
    ),
    style: AnimatedToastStyle(
      boxDecoration: AnimatedToastBoxDecoration(
        initialBackgroundColor: Colors.blue,
        finalBackgroundColor: Colors.deepPurpleAccent,
      ),
    ),
    position: AnimatedToastPosition(top: false),
    animationAlignment: AnimatedToastStartOf.bottom,
  );
}

void showRightToast(BuildContext context) {
  AnimatedToast.show(
    context: context,
    messageData: MessageData(title: 'Info', subtitle: 'This is an info toast.'),
    position: AnimatedToastPosition(top: true),
    duration: AnimatedToastDuration(begin: Duration(milliseconds: 100)),
    animationAlignment: AnimatedToastStartOf.right,
    style: AnimatedToastStyle(
      boxDecoration: AnimatedToastBoxDecoration(color: Colors.white),
      leadingData: AnimatedToastLeadingData(withoutIcon: true),
    ),
  );
}
