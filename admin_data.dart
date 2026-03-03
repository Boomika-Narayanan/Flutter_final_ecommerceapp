import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../products/product_model.dart';

enum AppUserRole { user, admin }

enum OrderStatus { placed, sent, completed }

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.joinedAt,
  });

  final String id;
  final String name;
  final String email;
  final AppUserRole role;
  final DateTime joinedAt;
}

class OrderRecord {
  const OrderRecord({
    required this.id,
    required this.items,
    required this.total,
    required this.customerName,
    required this.customerEmail,
    required this.address,
    required this.placedAt,
    required this.status,
  });

  final String id;
  final List<Product> items;
  final double total;
  final String customerName;
  final String customerEmail;
  final String address;
  final DateTime placedAt;
  final OrderStatus status;

  OrderRecord copyWith({OrderStatus? status}) {
    return OrderRecord(
      id: id,
      items: items,
      total: total,
      customerName: customerName,
      customerEmail: customerEmail,
      address: address,
      placedAt: placedAt,
      status: status ?? this.status,
    );
  }
}

class UsersNotifier extends StateNotifier<List<AppUser>> {
  UsersNotifier()
      : super([
          AppUser(
            id: 'u-1001',
            name: 'Riya Sharma',
            email: 'riya@example.com',
            role: AppUserRole.user,
            joinedAt: DateTime(2026, 1, 12),
          ),
          AppUser(
            id: 'u-1002',
            name: 'Arjun Patel',
            email: 'arjun@example.com',
            role: AppUserRole.user,
            joinedAt: DateTime(2026, 1, 21),
          ),
          AppUser(
            id: 'u-1003',
            name: 'Admin One',
            email: 'admin@shopsphere.com',
            role: AppUserRole.admin,
            joinedAt: DateTime(2026, 1, 5),
          ),
        ]);

  AppUser upsertFromLogin({
    required String name,
    required String email,
    required AppUserRole role,
  }) {
    final index = state.indexWhere(
      (u) => u.email.toLowerCase() == email.toLowerCase(),
    );
    if (index != -1) {
      final existing = state[index];
      final updated = AppUser(
        id: existing.id,
        name: name.isEmpty ? existing.name : name,
        email: existing.email,
        role: role,
        joinedAt: existing.joinedAt,
      );
      final next = [...state];
      next[index] = updated;
      state = next;
      return updated;
    }

    final created = AppUser(
      id: 'u-${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      email: email,
      role: role,
      joinedAt: DateTime.now(),
    );
    state = [...state, created];
    return created;
  }
}

class OrdersNotifier extends StateNotifier<List<OrderRecord>> {
  OrdersNotifier() : super(const []);

  void add(OrderRecord order) {
    state = [order, ...state];
  }

  void markAsSent(String orderId) {
    state = [
      for (final order in state)
        if (order.id == orderId)
          order.copyWith(status: OrderStatus.sent)
        else
          order,
    ];
  }

  void markAsCompleted(String orderId) {
    state = [
      for (final order in state)
        if (order.id == orderId)
          order.copyWith(status: OrderStatus.completed)
        else
          order,
    ];
  }
}

class AdminProductNotifier extends StateNotifier<List<Product>> {
  AdminProductNotifier() : super(const []);

  void add(Product product) {
    state = [...state, product];
  }
}

final usersProvider = StateNotifierProvider<UsersNotifier, List<AppUser>>(
  (ref) => UsersNotifier(),
);

final currentUserProvider = StateProvider<AppUser?>((ref) => null);

final ordersProvider = StateNotifierProvider<OrdersNotifier, List<OrderRecord>>(
  (ref) => OrdersNotifier(),
);

final adminAddedProductsProvider =
    StateNotifierProvider<AdminProductNotifier, List<Product>>(
  (ref) => AdminProductNotifier(),
);
