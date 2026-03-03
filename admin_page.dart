import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../products/product_model.dart';
import 'admin_data.dart';

class AdminPage extends ConsumerStatefulWidget {
  const AdminPage({super.key});

  @override
  ConsumerState<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends ConsumerState<AdminPage>
    with SingleTickerProviderStateMixin {
  final _productFormKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _categoryController = TextEditingController(text: 'Electronics');
  final _imageUrlController = TextEditingController();
  final _detailsController = TextEditingController();
  late final TabController _tabController;

  static const _categories = [
    'Electronics',
    'Fashion',
    'Home',
    'Grocery',
    'Beauty',
    'Sports',
    'Books',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _priceController.dispose();
    _categoryController.dispose();
    _imageUrlController.dispose();
    _detailsController.dispose();
    super.dispose();
  }

  Future<void> _addProduct() async {
    if (!(_productFormKey.currentState?.validate() ?? false)) {
      return;
    }
    final id = DateTime.now().millisecondsSinceEpoch % 10000000;
    final product = Product(
      id: id,
      name: _nameController.text.trim(),
      price: double.parse(_priceController.text.trim()),
      category: _categoryController.text,
      imageUrl: _imageUrlController.text.trim().isEmpty
          ? null
          : _imageUrlController.text.trim(),
    );

    ref.read(adminAddedProductsProvider.notifier).add(product);
    try {
      await Supabase.instance.client.from('products').insert({
        'id': product.id,
        'name': product.name,
        'price': product.price,
        'category': product.category,
        'image_url': product.imageUrl,
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Product added locally. Supabase insert failed for current schema.',
            ),
          ),
        );
      }
    }

    if (!mounted) {
      return;
    }
    _nameController.clear();
    _priceController.clear();
    _imageUrlController.clear();
    _detailsController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Product added successfully')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(ordersProvider);
    final users = ref.watch(usersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () {
              ref.read(currentUserProvider.notifier).state = null;
              context.go('/');
            },
            icon: const Icon(Icons.logout),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Add Product', icon: Icon(Icons.add_box_outlined)),
            Tab(text: 'Orders', icon: Icon(Icons.receipt_long_outlined)),
            Tab(text: 'Users', icon: Icon(Icons.groups_2_outlined)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAddProductTab(),
          _buildOrdersTab(orders),
          _buildUsersTab(users),
        ],
      ),
    );
  }

  Widget _buildAddProductTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Create New Product',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        Form(
          key: _productFormKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Product Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    (value == null || value.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _priceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Price',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final parsed = double.tryParse(value?.trim() ?? '');
                  if (parsed == null || parsed <= 0) {
                    return 'Enter valid price';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _categoryController.text,
                items: _categories
                    .map(
                      (c) => DropdownMenuItem(
                        value: c,
                        child: Text(c),
                      ),
                    )
                    .toList(),
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  if (value != null) {
                    _categoryController.text = value;
                  }
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _imageUrlController,
                decoration: const InputDecoration(
                  labelText: 'Image URL',
                  hintText: 'https://...',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _detailsController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Details',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _addProduct,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Product'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOrdersTab(List<OrderRecord> orders) {
    if (orders.isEmpty) {
      return const Center(child: Text('No orders yet'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: orders.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final order = orders[index];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        order.id,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    _statusChip(order.status),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Customer: ${order.customerName}'),
                Text('Email: ${order.customerEmail}'),
                Text('Address: ${order.address}'),
                Text('Placed: ${order.placedAt.toLocal()}'),
                const SizedBox(height: 8),
                Text('Items (${order.items.length}):'),
                ...order.items.map(
                  (item) => Text(
                      '- ${item.name} (Rs ${item.price.toStringAsFixed(2)})'),
                ),
                const SizedBox(height: 8),
                Text(
                  'Total: Rs ${order.total.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (order.status == OrderStatus.placed)
                      ElevatedButton.icon(
                        onPressed: () {
                          ref
                              .read(ordersProvider.notifier)
                              .markAsSent(order.id);
                        },
                        icon: const Icon(Icons.local_shipping_outlined),
                        label: const Text('Send Order'),
                      ),
                    if (order.status == OrderStatus.sent)
                      FilledButton.tonalIcon(
                        onPressed: () {
                          ref
                              .read(ordersProvider.notifier)
                              .markAsCompleted(order.id);
                        },
                        icon: const Icon(Icons.task_alt_outlined),
                        label: const Text('Complete Order'),
                      ),
                    if (order.status == OrderStatus.completed)
                      const Chip(
                        avatar: Icon(Icons.check_circle_outline),
                        label: Text('Completed'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildUsersTab(List<AppUser> users) {
    if (users.isEmpty) {
      return const Center(child: Text('No users found'));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: users.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final user = users[index];
        return ListTile(
          tileColor: Colors.grey.shade50,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          leading: CircleAvatar(
            child: Text(
              user.name.isEmpty ? '?' : user.name[0].toUpperCase(),
            ),
          ),
          title: Text(user.name),
          subtitle: Text('${user.email}\nJoined: ${user.joinedAt.toLocal()}'),
          isThreeLine: true,
          trailing: Chip(
            label: Text(user.role == AppUserRole.admin ? 'Admin' : 'User'),
          ),
        );
      },
    );
  }

  Widget _statusChip(OrderStatus status) {
    if (status == OrderStatus.placed) {
      return const Chip(
        backgroundColor: Color(0xFFFFF3E0),
        label: Text('Placed'),
      );
    }
    if (status == OrderStatus.sent) {
      return const Chip(
        backgroundColor: Color(0xFFE3F2FD),
        label: Text('Sent'),
      );
    }
    return const Chip(
      backgroundColor: Color(0xFFE8F5E9),
      label: Text('Completed'),
    );
  }
}
