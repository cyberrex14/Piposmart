import 'package:material_ui/material_ui.dart';

import '../../domain/customer_model.dart';

class CustomerTable extends StatelessWidget {
  final List<CustomerModel> customers;
  final ValueChanged<CustomerModel> onEdit;
  final ValueChanged<CustomerModel> onToggleStatus;

  const CustomerTable({
    super.key,
    required this.customers,
    required this.onEdit,
    required this.onToggleStatus,
  });

  @override
  Widget build(BuildContext context) {
    if (customers.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text('Belum ada data pelanggan.'),
        ),
      );
    }

    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Nama Pelanggan')),
            DataColumn(label: Text('Nomor Telepon')),
            DataColumn(label: Text('Alamat')),
            DataColumn(label: Text('Status')),
            DataColumn(label: Text('Aksi')),
          ],
          rows: customers.map((customer) {
            return DataRow(
              cells: [
                DataCell(Text(customer.name)),
                DataCell(Text(customer.phone)),
                DataCell(
                  SizedBox(
                    width: 180,
                    child: Text(
                      customer.address?.isNotEmpty == true
                          ? customer.address!
                          : '-',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                DataCell(
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: customer.isActive
                          ? Colors.green.shade50
                          : Colors.red.shade50,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      customer.isActive ? 'Aktif' : 'Nonaktif',
                      style: TextStyle(
                        color: customer.isActive
                            ? Colors.green.shade700
                            : Colors.red.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Edit pelanggan',
                        onPressed: () => onEdit(customer),
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: Color(0xFFC62828),
                        ),
                      ),
                      IconButton(
                        tooltip: customer.isActive
                            ? 'Nonaktifkan pelanggan'
                            : 'Aktifkan pelanggan',
                        onPressed: () => onToggleStatus(customer),
                        icon: Icon(
                          customer.isActive
                              ? Icons.toggle_on
                              : Icons.toggle_off,
                          color: customer.isActive ? Colors.green : Colors.grey,
                          size: 30,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
