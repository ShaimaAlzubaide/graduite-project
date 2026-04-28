import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class CartReportPage extends StatelessWidget {
  final String cartId;

  const CartReportPage({super.key, required this.cartId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تقرير السلة')),
      body: Center(
        child: ElevatedButton.icon(
          icon: const Icon(Icons.picture_as_pdf),
          label: const Text("عرض التقرير الحالي"),
          onPressed: () async {
            final doc = await FirebaseFirestore.instance
                .collection('carts')
                .doc(cartId)
                .get();

            if (doc.exists) {
              final data = doc.data()!;

              // جلب مجموع الأسعار من الطلبات
              final totalPrice = await _calculateTotalPrice(cartId);

              final pdf = await _generateCartPdf(data, totalPrice);
              await Printing.layoutPdf(onLayout: (format) => pdf.save());
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("لم يتم العثور على بيانات السلة")),
              );
            }
          },
        ),
      ),
    );
  }

  Future<double> _calculateTotalPrice(String cartId) async {
    final ordersSnapshot = await FirebaseFirestore.instance
        .collection('carts')
        .doc(cartId)
        .collection('orders')
        .get();

    double total = 0.0;

    for (var doc in ordersSnapshot.docs) {
      final price = doc.data()['total_price_yer'];
      if (price != null && price is num) {
        total += price.toDouble();
      }
    }

    return total;
  }

  Future<pw.Document> _generateCartPdf(Map<String, dynamic> data, double totalPrice) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (context) {
          return pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text("تقرير السلة", style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 16),
                _buildField("رقم السلة", data['cart_number']),
                _buildField("اسم المتجر", data['store_name']),
                _buildField("عدد العملاء", data['client_count']),
                _buildField("تاريخ التسليم", data['delivery_datetime']),
                _buildField("تاريخ التحميل", data['upload_datetime']),
                _buildField("معرف المندوب", data['agent_id']),
                pw.Divider(),
                _buildField("الإجمالي الكلي (ريال يمني)", totalPrice.toStringAsFixed(2)),
              ],
            ),
          );
        },
      ),
    );

    return pdf;
  }

  pw.Widget _buildField(String label, dynamic value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Text("$label: ${value ?? 'غير متوفر'}", style: const pw.TextStyle(fontSize: 16)),
    );
  }
}
