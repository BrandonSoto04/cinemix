import 'package:animate_do/animate_do.dart';
import 'package:cinemix/presentation/providers/auth/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class UserProfileMenu extends ConsumerStatefulWidget {
  const UserProfileMenu({super.key});

  @override
  ConsumerState<UserProfileMenu> createState() => _UserProfileMenuState();
}

class _UserProfileMenuState extends ConsumerState<UserProfileMenu> {
  OverlayEntry? _logoutOverlayEntry;

  static const Color _navyPrimary = Color(0xFF132247);
  static const Color _borderDark = Color(0xFF0E172A);

  void _showLogoutOverlay() {
    if (_logoutOverlayEntry != null) return;

    final overlay = Overlay.of(context, rootOverlay: true);
    _logoutOverlayEntry = OverlayEntry(
      builder: (_) => Consumer(
        builder: (context, overlayRef, _) {
          final authState = overlayRef.watch(authProvider);
          final showOverlay =
              authState.isLoggingOut || authState.isLogoutSuccess;

          if (!showOverlay) return const SizedBox.shrink();

          return Positioned.fill(
            child: ColoredBox(
              color: Colors.black54,
              child: Center(
                child: ZoomIn(
                  duration: const Duration(milliseconds: 220),
                  child: Container(
                    width: 245,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 28,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 20,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      switchInCurve: Curves.easeOutBack,
                      child: authState.isLogoutSuccess
                          ? Column(
                              key: const ValueKey('logout-success'),
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ZoomIn(
                                  duration: const Duration(milliseconds: 350),
                                  child: Container(
                                    height: 68,
                                    width: 68,
                                    decoration: BoxDecoration(
                                      color: Colors.green.shade600,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.green
                                              .withValues(alpha: 0.35),
                                          blurRadius: 14,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.check_rounded,
                                      color: Colors.white,
                                      size: 40,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  '¡Sesión cerrada!',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green.shade700,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Hasta pronto',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(color: Colors.grey.shade600),
                                ),
                              ],
                            )
                          : Column(
                              key: const ValueKey('logout-loading'),
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox(
                                  height: 64,
                                  width: 64,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 4,
                                    color: _navyPrimary,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Text(
                                  'Cerrando sesión...',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: _borderDark,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Finalizando tu sesión',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(color: Colors.grey.shade600),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );

    overlay.insert(_logoutOverlayEntry!);
  }

  void _removeLogoutOverlay() {
    _logoutOverlayEntry?.remove();
    _logoutOverlayEntry = null;
  }

  @override
  void dispose() {
    _removeLogoutOverlay();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(authProvider, (previous, next) {
      final wasActive = (previous?.isLoggingOut ?? false) ||
          (previous?.isLogoutSuccess ?? false);
      final isActive = next.isLoggingOut || next.isLogoutSuccess;

      if (!wasActive && isActive) {
        _showLogoutOverlay();
      } else if (wasActive && !isActive) {
        _removeLogoutOverlay();
      }
    });

    final user = ref.watch(authProvider).user;
    final colors = Theme.of(context).colorScheme;

    if (user == null) return const SizedBox.shrink();

    final initial = user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U';

    return PopupMenuButton<String>(
      tooltip: 'Cuenta',
      offset: const Offset(0, 44),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onSelected: (value) async {
        if (value == 'logout') {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: const Text('Cerrar sesión'),
              content: const Text('¿Seguro que quieres salir de tu cuenta?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('Salir'),
                ),
              ],
            ),
          );

          if (confirm == true) {
            await ref.read(authProvider.notifier).logoutUser();
          }
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.name,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),
              Text(
                user.email,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'logout',
          child: Row(
            children: [
              Icon(Icons.logout_rounded, color: Colors.redAccent, size: 20),
              SizedBox(width: 10),
              Text(
                'Cerrar sesión',
                style: TextStyle(color: Colors.redAccent),
              ),
            ],
          ),
        ),
      ],
      child: CircleAvatar(
        radius: 16,
        backgroundColor: colors.primary,
        child: Text(
          initial,
          style: TextStyle(
            color: colors.onPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}