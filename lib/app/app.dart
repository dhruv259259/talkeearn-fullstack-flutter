import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/route_names.dart';
import '../core/di/injection_container.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/billing/presentation/bloc/wallet_bloc.dart';
import '../features/chat/presentation/bloc/chat_bloc.dart';
import '../features/call/presentation/bloc/call_bloc.dart';
import '../features/call/presentation/bloc/call_state.dart';
import '../features/call/domain/entities/call_session_entity.dart';
import '../features/call/presentation/pages/calling_screen.dart';
import '../features/call/presentation/pages/incoming_call_screen.dart';
import '../features/call/presentation/pages/audio_call_screen.dart';
import '../features/call/presentation/pages/video_call_screen.dart';
import '../features/call/presentation/pages/call_summary_screen.dart';
import '../features/discovery/presentation/bloc/discovery_bloc.dart';
import '../core/services/socket_service.dart';
import 'routes/app_router.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final AuthBloc _authBloc;
  late final DiscoveryBloc _discoveryBloc;
  late final WalletBloc _walletBloc;
  late final ChatBloc _chatBloc;
  late final CallBloc _callBloc;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authBloc = sl<AuthBloc>()..add(const AuthCheckRequested());
    _discoveryBloc = sl<DiscoveryBloc>();
    _walletBloc = sl<WalletBloc>()..add(const LoadWallet());
    _chatBloc = sl<ChatBloc>();
    _callBloc = sl<CallBloc>();
    _router = createRouter(_authBloc);
  }

  @override
  void dispose() {
    _authBloc.close();
    _discoveryBloc.close();
    _walletBloc.close();
    _chatBloc.close();
    _callBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: _authBloc),
        BlocProvider<DiscoveryBloc>.value(value: _discoveryBloc),
        BlocProvider<WalletBloc>.value(value: _walletBloc),
        BlocProvider<ChatBloc>.value(value: _chatBloc),
        BlocProvider<CallBloc>.value(value: _callBloc),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<AuthBloc, AuthState>(
            listener: (context, state) {
              if (state is AuthAuthenticated) {
                sl<SocketService>().connect();
              } else if (state is AuthUnauthenticated) {
                sl<SocketService>().disconnect();
              }
            },
          ),
          BlocListener<WalletBloc, WalletState>(
            listener: (context, state) {
              if (state is InsufficientBalance) {
                _showInsufficientBalanceDialog(context, state);
              }
            },
          ),
          BlocListener<CallBloc, CallState>(
            listener: (context, state) {
              if (state is Calling && state.sessionId == null) {
                _showCallingScreen(context);
              } else if (state is IncomingCall) {
                _showIncomingCallScreen(context);
              } else if (state is CallActive && state.activeData == null) {
                // First time moving to active, show the screen
                if (state.session.callType == CallType.video) {
                  _showVideoCallScreen(context);
                } else {
                  _showAudioCallScreen(context);
                }
              } else if (state is CallSummary) {
                _showCallSummaryScreen(context, state);
              }
            },
          ),
        ],
        child: MaterialApp.router(
          title: 'Nemile',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark,
          routerConfig: _router,
        ),
      ),
    );
  }

  void _showInsufficientBalanceDialog(BuildContext context, InsufficientBalance state) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Low Balance'),
        content: Text(
          'Insufficient credits to start this interaction. '
          'You need at least ${state.requiredAmount.toStringAsFixed(0)} credits. '
          'Current balance: ${state.currentBalance.toStringAsFixed(0)} ¢',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _router.push('${RouteNames.callerShell}/${RouteNames.callerWallet}');
            },
            child: const Text('Purchase Credits'),
          ),
        ],
      ),
    );
  }

  void _showCallingScreen(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CallingScreen()),
    );
  }

  void _showIncomingCallScreen(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const IncomingCallScreen()),
    );
  }

  void _showAudioCallScreen(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AudioCallScreen()),
    );
  }

  void _showVideoCallScreen(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const VideoCallScreen()),
    );
  }

  void _showCallSummaryScreen(BuildContext context, CallSummary summary) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => CallSummaryScreen(summary: summary)),
    );
  }
}
