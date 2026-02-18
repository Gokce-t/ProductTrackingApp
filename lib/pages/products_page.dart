import 'package:flutter/material.dart';
import '../models/product.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final List<Product> _items = [
    Product(id: 1, name: 'Mouse', price: 19.9, stock: 12, description: 'Kablosuz'),
    Product(id: 2, name: 'Klavye', price: 49.0, stock: 5),
  ];
  int _autoId = 3;
  String? _username; // login'den geliyor (arg)

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _username ??= (ModalRoute.of(context)?.settings.arguments as String?);
  }

  Future<void> _addOrEdit({Product? editing}) async {
    final result = await showDialog<Product>(
      context: context,
      builder: (_) => _ProductDialog(product: editing),
    );
    if (result == null) return;

    setState(() {
      if (editing == null) {
        _items.add(result.copyWith(id: _autoId++));
      } else {
        final i = _items.indexWhere((p) => p.id == editing.id);
        if (i != -1) _items[i] = result.copyWith(id: editing.id);
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(editing == null ? 'Ürün eklendi' : 'Ürün güncellendi')),
    );
  }

  void _delete(Product p) {
    setState(() => _items.removeWhere((e) => e.id == p.id));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ürün silindi')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Management'),
        actions: [
          if (_username != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(child: Text('👋 $_username')),
            ),
          IconButton(
            tooltip: 'Çıkış',
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.of(context).pushReplacementNamed('/login'),
          ),
        ],
      ),
      body: _items.isEmpty
          ? const Center(child: Text('Henüz ürün yok. + ile ekleyin.'))
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: _items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final p = _items[i];
                return Dismissible(
                  key: ValueKey(p.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    color: Colors.red,
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  confirmDismiss: (_) async {
                    return await showDialog<bool>(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text('Silinsin mi?'),
                            content: Text('"${p.name}" silinecek.'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Vazgeç')),
                              FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sil')),
                            ],
                          ),
                        ) ??
                        false;
                  },
                  onDismissed: (_) => _delete(p),
                  child: ListTile(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    tileColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                    title: Text(p.name),
                    subtitle: Text('₺${p.price.toStringAsFixed(2)} • Stok: ${p.stock}${p.description != null ? " • ${p.description}" : ""}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => _addOrEdit(editing: p),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addOrEdit(),
        icon: const Icon(Icons.add),
        label: const Text('Ürün Ekle'),
      ),
    );
  }
}

class _ProductDialog extends StatefulWidget {
  const _ProductDialog({required this.product});
  final Product? product;

  @override
  State<_ProductDialog> createState() => _ProductDialogState();
}

class _ProductDialogState extends State<_ProductDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _stock;
  late final TextEditingController _desc;

  @override
  void initState() {
    super.initState();
    _name  = TextEditingController(text: widget.product?.name ?? '');
    _price = TextEditingController(text: widget.product?.price.toString() ?? '');
    _stock = TextEditingController(text: widget.product?.stock.toString() ?? '');
    _desc  = TextEditingController(text: widget.product?.description ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _stock.dispose();
    _desc.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final price = double.parse(_price.text.replaceAll(',', '.'));
    final stock = int.parse(_stock.text);
    final result = Product(
      id: widget.product?.id ?? 0,
      name: _name.text.trim(),
      price: price,
      stock: stock,
      description: _desc.text.trim().isEmpty ? null : _desc.text.trim(),
    );
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.product == null ? 'Ürün Ekle' : 'Ürünü Düzenle'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Ürün Adı', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Zorunlu alan' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _price,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Fiyat (₺)', border: OutlineInputBorder()),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Zorunlu alan';
                  final p = double.tryParse(v.replaceAll(',', '.'));
                  if (p == null || p < 0) return 'Geçerli bir fiyat girin';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _stock,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Stok', border: OutlineInputBorder()),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Zorunlu alan';
                  final s = int.tryParse(v);
                  if (s == null || s < 0) return 'Geçerli bir stok girin';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _desc,
                decoration: const InputDecoration(labelText: 'Açıklama (ops.)', border: OutlineInputBorder()),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Vazgeç')),
        FilledButton(onPressed: _submit, child: const Text('Kaydet')),
      ],
    );
  }
}