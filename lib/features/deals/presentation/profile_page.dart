import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'package:dealhunter/core/state/view_state.dart';
import 'package:dealhunter/core/widgets/empty_view.dart';
import 'package:dealhunter/core/widgets/error_view.dart';
import 'package:dealhunter/core/widgets/loading_view.dart';
import 'package:dealhunter/core/widgets/theme_toggle_tile.dart';
import 'package:dealhunter/features/auth/domain/app_user.dart';
import 'package:dealhunter/features/auth/presentation/auth_view_model.dart';
import 'package:dealhunter/features/deals/domain/deal.dart';
import 'package:dealhunter/features/deals/presentation/my_deals_view_model.dart';

/// Perfil: datos del usuario, "Mis ofertas", tema y cierre de sesion.
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _priceFormat = NumberFormat.currency(symbol: r'$');

  @override
  void initState() {
    super.initState();
    // Vive en el ShellRoute: se vuelve a cargar cada vez que entras al perfil.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadMyDeals();
    });
  }

  Future<void> _loadMyDeals() async {
    final user = context.read<AuthViewModel>().user;
    if (user == null || !user.isHunter) return;
    await context.read<MyDealsViewModel>().load(user.id);
  }

  Future<void> _openDeal(Deal deal) async {
    await context.push('/deals/${deal.id}');
    // Al volver, la oferta pudo editarse o eliminarse.
    if (mounted) _loadMyDeals();
  }

  Future<void> _confirmSignOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Quieres cerrar tu sesión en este dispositivo?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final auth = context.read<AuthViewModel>();
    await auth.signOut();
    // Si salio bien, el redirect del router lleva solo a /sign-in.
    if (!mounted) return;
    final error = auth.errorMessage;
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: user == null
          ? const LoadingView()
          : RefreshIndicator(
              onRefresh: _loadMyDeals,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _UserHeader(user: user),
                  const Divider(),
                  const ThemeToggleTile(),
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: Text(
                      'Mis ofertas',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  _buildMyDeals(user),
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: OutlinedButton.icon(
                      onPressed: auth.isLoading ? null : _confirmSignOut,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      icon: const Icon(Icons.logout),
                      label: const Text('Cerrar sesión'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildMyDeals(AppUser user) {
    if (!user.isHunter) {
      return const EmptyView(
        message:
            'Los consumidores no publican ofertas. '
            'Para publicar necesitas una cuenta de cazador.',
      );
    }

    final vm = context.watch<MyDealsViewModel>();
    switch (vm.state) {
      case ViewState.loading:
        return const Padding(padding: EdgeInsets.all(24), child: LoadingView());
      case ViewState.empty:
        return const EmptyView(message: 'Aún no has publicado ofertas.');
      case ViewState.error:
        return ErrorView(
          message: vm.errorMessage ?? 'No se pudieron cargar tus ofertas.',
          onRetry: _loadMyDeals,
        );
      case ViewState.data:
        return Column(
          children: [
            for (final deal in vm.deals)
              _MyDealTile(
                deal: deal,
                priceFormat: _priceFormat,
                onTap: () => _openDeal(deal),
              ),
          ],
        );
    }
  }
}

class _UserHeader extends StatelessWidget {
  const _UserHeader({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final roleLabel = user.isHunter ? 'Cazador' : 'Consumidor';

    return Column(
      children: [
        ListTile(
          leading: const CircleAvatar(child: Icon(Icons.person)),
          title: Text(user.username),
          subtitle: Text(user.email),
        ),
        ListTile(
          leading: Icon(
            user.isHunter ? Icons.local_offer : Icons.shopping_bag_outlined,
          ),
          title: Text('Rol: $roleLabel'),
          subtitle: Text(
            user.isHunter
                ? 'Puedes publicar, editar y eliminar tus ofertas.'
                : 'Puedes ver y filtrar ofertas.',
          ),
        ),
      ],
    );
  }
}

class _MyDealTile extends StatelessWidget {
  const _MyDealTile({
    required this.deal,
    required this.priceFormat,
    required this.onTap,
  });

  final Deal deal;
  final NumberFormat priceFormat;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isActive =
        deal.status == 'active' && deal.expiresAt.isAfter(DateTime.now());
    final details = [
      ?deal.storeName,
      priceFormat.format(deal.dealPrice),
      '-${deal.discountPercent.toStringAsFixed(0)} %',
      isActive ? 'Activa' : 'Vencida',
    ].join(' · ');

    return ListTile(
      leading: Icon(isActive ? Icons.local_offer : Icons.history),
      title: Text(deal.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(details),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
