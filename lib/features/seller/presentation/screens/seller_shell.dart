import 'package:flutter/material.dart';
import 'package:vannstore_app/core/theme/vann_colors.dart';
import 'package:vannstore_app/core/widgets/vann_seller_bottom_nav.dart';
import 'package:vannstore_app/features/seller/presentation/screens/seller_orders_screen.dart';
import 'package:vannstore_app/features/seller/presentation/screens/seller_products_screen.dart';
import 'package:vannstore_app/features/seller/presentation/screens/seller_summary_screen.dart';
import 'package:vannstore_app/features/seller/state/seller_store_controller.dart';

/// Root navigation shell for the Seller module (`S1`, `S2`, `S4`, plus `S3` pushed from `S2`).
class SellerShell extends StatefulWidget {
  const SellerShell({
    super.key,
    this.controller,
  });

  final SellerStoreController? controller;

  @override
  State<SellerShell> createState() => _SellerShellState();
}

class _SellerShellState extends State<SellerShell> {
  late final SellerStoreController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? SellerStoreController();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: VannColors.bg,
          body: IndexedStack(
            index: _controller.selectedTabIndex,
            children: [
              SellerSummaryScreen(controller: _controller),
              SellerProductsScreen(controller: _controller),
              SellerOrdersScreen(controller: _controller),
            ],
          ),
          bottomNavigationBar: VannSellerBottomNav(
            currentIndex: _controller.selectedTabIndex,
            onSelectTab: _controller.selectTab,
            onProfileTap: () {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Profil toko belum termasuk dalam modul Penjual saat ini.',
                    ),
                  ),
                );
            },
          ),
        );
      },
    );
  }
}

