import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../data/food_data.dart';
import '../models/cart_item.dart';
import '../routes/app_routes.dart';
import '../services/cart_service.dart';
import '../widgets/food_card.dart';
import '../widgets/user_greeting.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 150,
            backgroundColor: scheme.primary,
            foregroundColor: Colors.white,
            actions: [
              // Ikon keranjang + badge jumlah item
              ValueListenableBuilder<List<CartItem>>(
                valueListenable: CartService.items,
                builder: (context, items, _) {
                  final total = CartService.totalQty;
                  return IconButton(
                    tooltip: 'Keranjang',
                    icon: Badge(
                      isLabelVisible: total > 0,
                      label: Text('$total'),
                      child: const Icon(Icons.shopping_cart_outlined),
                    ),
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRoutes.cart),
                  );
                },
              ),
              IconButton(
                tooltip: 'Keluar',
                icon: const Icon(Icons.logout),
                onPressed: () => FirebaseAuth.instance.signOut(),
              ),
              const SizedBox(width: 4),
            ],
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              title: const Text(
                'Warung Makan',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.deepOrange.shade700, Colors.orange],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: EdgeInsets.only(top: 60, right: 20),
                    child: Icon(Icons.ramen_dining,
                        size: 70, color: Colors.white24),
                  ),
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: UserGreeting(),
            ),
          ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(
                'Menu Favorit',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList.separated(
              itemCount: foods.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, index) => FoodCard(food: foods[index]),
            ),
          ),
        ],
      ),
    );
  }
}
