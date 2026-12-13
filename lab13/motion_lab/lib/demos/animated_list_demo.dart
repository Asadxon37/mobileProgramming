import 'package:flutter/material.dart';

class AnimatedListDemo extends StatefulWidget {
  const AnimatedListDemo({super.key});

  @override
  State<AnimatedListDemo> createState() => _AnimatedListDemoState();
}

class _AnimatedListDemoState extends State<AnimatedListDemo> {
  final _listKey = GlobalKey<AnimatedListState>();
  final _items = <int>[1, 2, 3];
  int _next = 4;

  void _add() {
    _items.insert(0, _next++);
    _listKey.currentState!.insertItem(0, duration: const Duration(milliseconds: 300));
  }

  void _remove(int index) {
    final removed = _items.removeAt(index);
    _listKey.currentState!.removeItem(
      index,
      (context, animation) => _buildItem(removed, animation, removing: true),
      duration: const Duration(milliseconds: 300),
    );
  }

  Widget _buildItem(int item, Animation<double> animation, {bool removing = false}) {
    return SizeTransition(
      sizeFactor: animation,
      child: FadeTransition(
        opacity: animation,
        child: Card(
          child: ListTile(
            title: Text('Item $item'),
            trailing: removing
                ? null
                : IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _remove(_items.indexOf(item)),
                  ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Animated list'),
        actions: [
          IconButton(
            tooltip: 'Shopping list',
            icon: const Icon(Icons.shopping_cart),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ShoppingListDemo()),
            ),
          ),
        ],
      ),
      body: AnimatedList(
        key: _listKey,
        initialItemCount: _items.length,
        itemBuilder: (context, index, animation) => _buildItem(_items[index], animation),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _add,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _Item {
  const _Item(this.name, this.note);
  final String name;
  final String note;
}

/// T14: shopping list with AnimatedList, and the same screen with AnimatedGrid.
class ShoppingListDemo extends StatefulWidget {
  const ShoppingListDemo({super.key});

  @override
  State<ShoppingListDemo> createState() => _ShoppingListDemoState();
}

class _ShoppingListDemoState extends State<ShoppingListDemo> {
  final _listKey = GlobalKey<AnimatedListState>();
  final _gridKey = GlobalKey<AnimatedGridState>();
  final _text = TextEditingController();
  final _items = <_Item>[
    const _Item('Milk', '2 litres'),
    const _Item('Bread', 'whole wheat'),
    const _Item('Rice', '1 kg'),
  ];
  bool _grid = false;
  bool _clearing = false;

  static const _insertDuration = Duration(milliseconds: 350);
  static const _removeDuration = Duration(milliseconds: 300);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _add() {
    final name = _text.text.trim();
    if (name.isEmpty) return;
    _items.insert(0, _Item(name, 'just added'));
    _text.clear();
    if (_grid) {
      _gridKey.currentState!.insertItem(0, duration: _insertDuration);
    } else {
      _listKey.currentState!.insertItem(0, duration: _insertDuration);
    }
    setState(() {}); // refresh the counter and the empty message
  }

  void _removeAt(int index) {
    final removed = _items.removeAt(index);
    Widget builder(BuildContext context, Animation<double> animation) =>
        _removedTile(removed, animation);
    if (_grid) {
      _gridKey.currentState!.removeItem(index, builder, duration: _removeDuration);
    } else {
      _listKey.currentState!.removeItem(index, builder, duration: _removeDuration);
    }
    setState(() {});
  }

  Future<void> _clearAll() async {
    if (_clearing) return;
    _clearing = true;
    while (_items.isNotEmpty) {
      if (!mounted) break;
      _removeAt(0);
      await Future<void>.delayed(const Duration(milliseconds: 80));
    }
    _clearing = false;
  }

  Widget _card(_Item item, {required bool removing, VoidCallback? onRemove}) {
    return Card(
      child: ListTile(
        title: Text(item.name),
        subtitle: Text(removing ? 'removing…' : item.note),
        trailing: removing
            ? null
            : IconButton(icon: const Icon(Icons.close), onPressed: onRemove),
      ),
    );
  }

  // Insert: slide in from the right.
  Widget _insertedTile(_Item item, Animation<double> animation) {
    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
          .chain(CurveTween(curve: Curves.easeOut))
          .animate(animation),
      child: _card(item,
          removing: false, onRemove: () => _removeAt(_items.indexOf(item))),
    );
  }

  // Remove: fade and shrink, still showing its own name.
  Widget _removedTile(_Item item, Animation<double> animation) {
    final tile = FadeTransition(opacity: animation, child: _card(item, removing: true));
    return _grid
        ? ScaleTransition(scale: animation, child: tile)
        : SizeTransition(sizeFactor: animation, child: tile);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping list'),
        actions: [
          IconButton(
            tooltip: _grid ? 'Show as list' : 'Show as grid',
            icon: Icon(_grid ? Icons.view_list : Icons.grid_view),
            onPressed: () => setState(() => _grid = !_grid),
          ),
          TextButton(onPressed: _clearAll, child: const Text('Clear all')),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _text,
                    decoration: const InputDecoration(
                      hintText: 'Add an item…',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _add(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _add, child: const Text('Add')),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                if (_grid)
                  AnimatedGrid(
                    key: _gridKey,
                    initialItemCount: _items.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 2.2,
                    ),
                    itemBuilder: (context, index, animation) =>
                        _insertedTile(_items[index], animation),
                  )
                else
                  AnimatedList(
                    key: _listKey,
                    initialItemCount: _items.length,
                    itemBuilder: (context, index, animation) =>
                        _insertedTile(_items[index], animation),
                  ),
                if (_items.isEmpty)
                  const Center(child: Text('Your list is empty. Add something above.')),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: OutlinedButton(
              onPressed: null,
              child: Text('${_items.length} items'),
            ),
          ),
        ],
      ),
    );
  }
}
