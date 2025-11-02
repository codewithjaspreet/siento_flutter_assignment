import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/app_theme.dart';
import 'features/chat/presentation/chat_screen.dart';
import 'features/chat/presentation/bloc/chat_bloc.dart';
import 'features/chat/data/repositories/chat_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Voice Chat',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: BlocProvider(
        create: (context) => ChatBloc(
          chatRepository: ChatRepository(),
        ),
        child: const ChatScreen(),
      ),
    );
  }
}