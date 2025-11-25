import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  CollectionReference get _inventoryCol =>
      FirebaseFirestore.instance.collection('inventory');

  @override
  Widget build(BuildContext context) {
    const Color bgCard = Color(0xFF11172D);
    const Color headerColor = Color(0xFF7A88B7);

    return Container(
      color: const Color(0xFF050816),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // -------------------- TITULO + BUSCADOR + NUEVO --------------------
            Row(
              children: [
                const Text(
                  'Inventario',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '· Gestión de productos',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 13,
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: 280,
                  height: 40,
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Color(0xFF7079B5),
                        size: 20,
                      ),
                      hintText: 'Buscar producto o categoría…',
                      hintStyle: const TextStyle(
                        color: Color(0xFF7079B5),
                        fontSize: 13,
                      ),
                      filled: true,
                      fillColor: const Color(0xFF0D1024),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Color(0xFF1A2040)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: Color(0xFF3A63F0),
                          width: 1.2,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  height: 40,
                  child: ElevatedButton.icon(
                    onPressed: () => _openProductDialog(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3A63F0),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                    ),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text(
                      'Nuevo producto',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // -------------------- TABLA --------------------
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: bgCard,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.35),
                      blurRadius: 18,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(16),
                child: StreamBuilder<QuerySnapshot>(
                  stream: _inventoryCol.orderBy('productName').snapshots(),
                  builder: (context, snapshot) {
                    // ---- ERROR FIRESTORE ----
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Error al cargar inventario:\n${snapshot.error}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 13,
                          ),
                        ),
                      );
                    }

                    // ---- CARGANDO INICIALMENTE ----
                    if (!snapshot.hasData) {
                      return const Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.blueAccent,
                          ),
                        ),
                      );
                    }

                    final docs = snapshot.data!.docs;

                    // filtro por búsqueda
                    final query = _searchCtrl.text.trim().toLowerCase();
                    final filtered = docs.where((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final name =
                          (data['productName'] ?? '').toString().toLowerCase();
                      final category =
                          (data['category'] ?? '').toString().toLowerCase();

                      if (query.isEmpty) return true;
                      return name.contains(query) || category.contains(query);
                    }).toList();

                    if (filtered.isEmpty) {
                      return const Center(
                        child: Text(
                          'No se encontraron productos.\nUsa "Nuevo producto" para registrar el primero.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFFCED3FF),
                            fontSize: 14,
                          ),
                        ),
                      );
                    }

                    return Scrollbar(
                      thumbVisibility: true,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minWidth: 1200),
                          child: SingleChildScrollView(
                            child: DataTable(
                              headingRowHeight: 42,
                              dataRowHeight: 62,
                              columnSpacing: 28,
                              horizontalMargin: 16,
                              headingTextStyle: const TextStyle(
                                color: headerColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                              dataTextStyle: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                              columns: const [
                                DataColumn(label: Text('ID')),
                                DataColumn(label: Text('N_PRODUCTO')),
                                DataColumn(label: Text('CATEGORIA')),
                                DataColumn(label: Text('STOCK DISPONIBLE')),
                                DataColumn(
                                  label: Text('TOTAL COSTO (STOCK ACTUAL)'),
                                ),
                                DataColumn(
                                  label: Text('COSTO UNIT (STOCK ACTUAL)'),
                                ),
                                DataColumn(label: Text('FOTO')),
                                DataColumn(label: Text('ACCIONES')),
                              ],
                              rows: filtered.map((doc) {
                                final data = doc.data() as Map<String, dynamic>;

                                final id = doc.id;
                                final name = data['productName'] ?? '—';
                                final category = data['category'] ?? '—';
                                final stock = data['stockAvailable'] ?? 0;
                                final totalCost = data['totalCost'] ?? 0;
                                final unitCost = data['unitCost'] ?? 0;
                                final photoUrl = data['photoUrl'] ?? '';

                                String format(dynamic v, {int decimals = 2}) {
                                  if (v is num) {
                                    return v.toStringAsFixed(decimals);
                                  }
                                  return '-';
                                }

                                return DataRow(
                                  cells: [
                                    DataCell(Text(id)),
                                    DataCell(Text(name.toString())),
                                    DataCell(Text(category.toString())),
                                    DataCell(Text(
                                      format(stock, decimals: 0),
                                    )),
                                    DataCell(Text(
                                      '\$ ${format(totalCost)}',
                                    )),
                                    DataCell(Text(
                                      '\$ ${format(unitCost)}',
                                    )),
                                    DataCell(
                                      photoUrl.isNotEmpty
                                          ? ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              child: Image.network(
                                                photoUrl,
                                                width: 46,
                                                height: 46,
                                                fit: BoxFit.cover,
                                                errorBuilder: (context, error,
                                                        stackTrace) =>
                                                    const Icon(
                                                  Icons.broken_image_outlined,
                                                  color: Color(0xFF7079B5),
                                                  size: 20,
                                                ),
                                              ),
                                            )
                                          : Container(
                                              width: 46,
                                              height: 46,
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF1C2340),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: const Icon(
                                                Icons.image_not_supported,
                                                color: Color(0xFF7079B5),
                                                size: 20,
                                              ),
                                            ),
                                    ),
                                    DataCell(
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            tooltip: 'Editar',
                                            icon: const Icon(
                                              Icons.edit_outlined,
                                              size: 18,
                                              color: Colors.white70,
                                            ),
                                            onPressed: () => _openProductDialog(
                                              doc: doc,
                                            ),
                                          ),
                                          IconButton(
                                            tooltip: 'Eliminar',
                                            icon: const Icon(
                                              Icons.delete_outline,
                                              size: 18,
                                              color: Colors.redAccent,
                                            ),
                                            onPressed: () =>
                                                _confirmDelete(doc),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===================================================================
  //                       CRUD: NUEVO / EDITAR PRODUCTO
  // ===================================================================

  Future<void> _openProductDialog({DocumentSnapshot? doc}) async {
    final bool isEdit = doc != null;
    final data = doc?.data() as Map<String, dynamic>? ?? <String, dynamic>{};

    final _formKey = GlobalKey<FormState>();

    final idCtrl = TextEditingController(text: isEdit ? doc!.id : '');
    final nameCtrl =
        TextEditingController(text: data['productName']?.toString() ?? '');
    final categoryCtrl =
        TextEditingController(text: data['category']?.toString() ?? '');
    final stockCtrl =
        TextEditingController(text: data['stockAvailable']?.toString() ?? '');
    final unitCostCtrl =
        TextEditingController(text: data['unitCost']?.toString() ?? '');
    final totalCostCtrl =
        TextEditingController(text: data['totalCost']?.toString() ?? '');
    final photoUrlCtrl =
        TextEditingController(text: data['photoUrl']?.toString() ?? '');

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        bool saving = false;

        Future<void> save() async {
          if (!_formKey.currentState!.validate()) return;

          try {
            saving = true;
            (context as Element).markNeedsBuild();

            String id = idCtrl.text.trim();
            final String name = nameCtrl.text.trim();
            final String category = categoryCtrl.text.trim();
            final num stock = num.tryParse(stockCtrl.text.trim()) ?? 0;
            final num unitCost = num.tryParse(unitCostCtrl.text.trim()) ?? 0;
            num totalCost = num.tryParse(totalCostCtrl.text.trim()) ?? 0;

            // Si no ponen total, se calcula
            if (totalCost == 0 && stock > 0 && unitCost > 0) {
              totalCost = stock * unitCost;
            }

            final String photoUrl = photoUrlCtrl.text.trim();

            DocumentReference ref;

            if (isEdit) {
              ref = _inventoryCol.doc(doc!.id);
            } else {
              if (id.isEmpty) {
                ref = _inventoryCol.doc(); // id automático
                id = ref.id;
              } else {
                ref = _inventoryCol.doc(id);
              }
            }

            await ref.set({
              'productName': name,
              'category': category,
              'stockAvailable': stock,
              'unitCost': unitCost,
              'totalCost': totalCost,
              'photoUrl': photoUrl,
              'updatedAt': FieldValue.serverTimestamp(),
            }, SetOptions(merge: true));

            if (!mounted) return;
            Navigator.of(context).pop();

            ScaffoldMessenger.of(this.context).showSnackBar(
              SnackBar(
                content: Text(
                  isEdit
                      ? 'Producto actualizado correctamente'
                      : 'Producto creado correctamente',
                ),
                behavior: SnackBarBehavior.floating,
                backgroundColor: Colors.green.shade600,
              ),
            );
          } catch (e) {
            saving = false;
            (context as Element).markNeedsBuild();
            ScaffoldMessenger.of(this.context).showSnackBar(
              SnackBar(
                content: Text('Error al guardar: $e'),
                behavior: SnackBarBehavior.floating,
                backgroundColor: Colors.red.shade700,
              ),
            );
          }
        }

        return StatefulBuilder(
          builder: (context, setLocalState) {
            void setSaving(bool v) {
              saving = v;
              setLocalState(() {});
            }

            return AlertDialog(
              backgroundColor: const Color(0xFF11172D),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: Text(
                isEdit ? 'Editar producto' : 'Nuevo producto',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              content: SizedBox(
                width: 480,
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // ID (solo editable en nuevo)
                        TextFormField(
                          controller: idCtrl,
                          enabled: !isEdit,
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(
                            labelText: 'ID (opcional)',
                            labelStyle: TextStyle(
                              color: Color(0xFF7079B5),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: nameCtrl,
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(
                            labelText: 'Nombre del producto',
                            labelStyle: TextStyle(
                              color: Color(0xFF7079B5),
                            ),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Ingresa el nombre';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: categoryCtrl,
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(
                            labelText: 'Categoría',
                            labelStyle: TextStyle(
                              color: Color(0xFF7079B5),
                            ),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Ingresa la categoría';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: stockCtrl,
                                style: const TextStyle(color: Colors.white),
                                keyboardType: TextInputType.numberWithOptions(
                                    decimal: false),
                                decoration: const InputDecoration(
                                  labelText: 'Stock disponible',
                                  labelStyle: TextStyle(
                                    color: Color(0xFF7079B5),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: unitCostCtrl,
                                style: const TextStyle(color: Colors.white),
                                keyboardType: TextInputType.numberWithOptions(
                                    decimal: true),
                                decoration: const InputDecoration(
                                  labelText: 'Costo unitario',
                                  prefixText: '\$ ',
                                  labelStyle: TextStyle(
                                    color: Color(0xFF7079B5),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: totalCostCtrl,
                          style: const TextStyle(color: Colors.white),
                          keyboardType:
                              TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            labelText:
                                'Total costo (opcional, se calcula si está vacío)',
                            prefixText: '\$ ',
                            labelStyle: TextStyle(
                              color: Color(0xFF7079B5),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: photoUrlCtrl,
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(
                            labelText: 'URL de foto (opcional)',
                            labelStyle: TextStyle(
                              color: Color(0xFF7079B5),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actionsPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              actions: [
                TextButton(
                  onPressed: saving ? null : () => Navigator.of(context).pop(),
                  child: const Text(
                    'Cancelar',
                    style: TextStyle(color: Color(0xFFCED3FF)),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: saving
                      ? null
                      : () async {
                          setSaving(true);
                          await save();
                          setSaving(false);
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3A63F0),
                  ),
                  child: saving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(isEdit ? 'Guardar cambios' : 'Crear'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ===================================================================
  //                             ELIMINAR
  // ===================================================================

  Future<void> _confirmDelete(DocumentSnapshot doc) async {
    final name = (doc.data() as Map<String, dynamic>)['productName'] ?? doc.id;

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF11172D),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text(
          'Eliminar producto',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          '¿Seguro que deseas eliminar "$name"? Esta acción no se puede deshacer.',
          style: const TextStyle(color: Color(0xFFCED3FF)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: Color(0xFFCED3FF)),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Eliminar',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _inventoryCol.doc(doc.id).delete();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Producto "$name" eliminado.'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.red.shade700,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al eliminar: $e'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }
}
