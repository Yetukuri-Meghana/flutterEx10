// lib/screens/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../helpers/database_helper.dart';
import '../models/product.dart';

class DashboardScreen extends StatefulWidget {
  final String userId;
  const DashboardScreen({super.key, required this.userId});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  final _searchController = TextEditingController();

  late Stream<List<Product>> _productsStream;
  Map<String, dynamic>? _userProfile;
  String _searchQuery = '';
  bool _loadingProfile = true;

  @override
  void initState() {
    super.initState();
    _productsStream = DatabaseHelper().getAllProducts();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    try {
      final profile = await DatabaseHelper().getUserProfile(widget.userId);
      if (!mounted) return;
      setState(() {
        _userProfile = profile;
        _loadingProfile = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _userProfile = null;
        _loadingProfile = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error loading profile: $e')));
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _clearFields() {
    _nameController.clear();
    _quantityController.clear();
    _priceController.clear();
  }

  Future<void> _showProductDialog({Product? existing}) async {
    if (existing != null) {
      _nameController.text = existing.name;
      _quantityController.text = existing.quantity.toString();
      _priceController.text = existing.price.toStringAsFixed(2);
    } else {
      _clearFields();
    }

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(existing == null ? 'Add Product' : 'Edit Product'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Product name')),
                const SizedBox(height: 8),
                TextField(controller: _quantityController, decoration: const InputDecoration(labelText: 'Quantity'), keyboardType: TextInputType.number),
                const SizedBox(height: 8),
                TextField(controller: _priceController, decoration: const InputDecoration(labelText: 'Price'), keyboardType: TextInputType.numberWithOptions(decimal: true)),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () { _clearFields(); Navigator.of(context).pop(); }, child: const Text('Cancel')),
            TextButton(
              onPressed: () async {
                final name = _nameController.text.trim();
                final qty = int.tryParse(_quantityController.text.trim()) ?? 0;
                final price = double.tryParse(_priceController.text.trim()) ?? 0.0;

                if (name.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Name is required')));
                  return;
                }

                try {
                  if (existing == null) {
                    await DatabaseHelper().insertProduct(Product(name: name, quantity: qty, price: price));
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Product added')));
                  } else {
                    final updated = Product(id: existing.id, name: name, quantity: qty, price: price);
                    await DatabaseHelper().updateProduct(updated);
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Product updated')));
                  }
                  _clearFields();
                  if (!mounted) return;
                  Navigator.of(context).pop();
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmDelete(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirm delete'),
        content: const Text('Are you sure you want to delete this product?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Yes')),
        ],
      ),
    );
    if (confirm == true) {
      try {
        await DatabaseHelper().deleteProduct(id);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Product deleted')));
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Delete failed: $e')));
      }
    }
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
  }

  Future<void> _refresh() async {
    await _loadUserProfile();
  }

  @override
  Widget build(BuildContext context) {
    final userName = _userProfile?['name'] as String?;
    final storeName = _userProfile?['store'] as String?;
    return Scaffold(
      appBar: AppBar(
        title: const Text('📦 Inventory Dashboard'),
        actions: [
          IconButton(onPressed: _refresh, icon: const Icon(Icons.refresh)),
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            if (_userProfile != null && _userProfile!['name'] != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Text(
                  'Welcome ${_userProfile!['name']}!',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.teal),
                  textAlign: TextAlign.center,
                ),
              ),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              child: ListTile(
                leading: const Icon(Icons.person_outline, size: 36),
                title: _loadingProfile ? const Text('Loading profile...') : Text(_userProfile?['name'] as String? ?? 'Unknown user', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(_userProfile?['store'] != null && (_userProfile!['store'] as String).isNotEmpty ? 'Store: ${_userProfile!['store']}' : 'Store: —'),
                trailing: IconButton(icon: const Icon(Icons.edit), onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile edit not implemented')))),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: TextField(controller: _searchController, decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search by product name'), onSubmitted: (v) => setState(() { _searchQuery = v.toLowerCase(); }))),
                const SizedBox(width: 8),
                ElevatedButton(onPressed: () => setState(() { _searchQuery = _searchController.text.toLowerCase(); }), child: const Text('Search')),
                const SizedBox(width: 8),
                TextButton(onPressed: () { _searchController.clear(); setState(() { _searchQuery = ''; }); }, child: const Text('Clear')),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: StreamBuilder<List<Product>>(
                stream: _productsStream,
                builder: (context, snapshot) {
                  if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  var products = snapshot.data!;
                  if (_searchQuery.isNotEmpty) {
                    products = products.where((p) => p.name.toLowerCase().contains(_searchQuery)).toList();
                  }
                  if (products.isEmpty) return const Center(child: Text('No products found'));
                  final totalValue = products.fold<double>(0.0, (sum, p) => sum + (p.quantity * p.price));
                  return Column(
                    children: [
                      Expanded(
                        child: RefreshIndicator(
                          onRefresh: _refresh,
                          child: ListView.builder(
                            itemCount: products.length,
                            itemBuilder: (context, index) {
                              final p = products[index];
                              final lowStock = p.quantity < 5;
                              return Card(
                                child: ListTile(
                                  title: Text(p.name),
                                  subtitle: Text('Qty: ${p.quantity}  •  Price: \$${p.price.toStringAsFixed(2)}'),
                                  leading: CircleAvatar(child: Text(p.quantity.toString())),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (lowStock) const Padding(padding: EdgeInsets.only(right: 8.0), child: Text('Low', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))),
                                      IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showProductDialog(existing: p)),
                                      IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _confirmDelete(p.id!)),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const Divider(),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Text('Total Stock Value: \$${totalValue.toStringAsFixed(2)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.teal)),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(onPressed: () => _showProductDialog(), child: const Icon(Icons.add)),
    );
  }
}