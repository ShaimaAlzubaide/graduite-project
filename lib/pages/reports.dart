import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'dart:typed_data';

class CartReportPage extends StatelessWidget {
  final String cartId;

  const CartReportPage({super.key, required this.cartId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تقرير السلة')),
      body: FutureBuilder<Uint8List>(
        future: _loadPdfData(cartId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError || !snapshot.hasData) {
            return const Center(child: Text("حدث خطأ أثناء تحميل التقرير"));
          } else {
            return PdfPreview(
              build: (format) async => snapshot.data!,
              canChangePageFormat: false,
              canChangeOrientation: false,
              pdfFileName: "تقرير_السلة.pdf",
            );
          }
        },
      ),
    );
  }

  Future<Uint8List> _loadPdfData(String cartId) async {
    final doc = await FirebaseFirestore.instance
        .collection('carts')
        .doc(cartId)
        .get();

    if (!doc.exists) {
      throw Exception("السلة غير موجودة");
    }

    final data = doc.data()!;
    final totalPrice = await _calculateTotalPrice(cartId);
    return await _generateCartPdf(data, totalPrice);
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

  Future<Uint8List> _generateCartPdf(Map<String, dynamic> data, double totalPrice) async {
    final pdf = pw.Document();

    // تحميل الخط Amiri من assets
    final fontData = await rootBundle.load('fonts/Amiri-Regular.ttf');
    final arabicFont = pw.Font.ttf(fontData);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        textDirection: pw.TextDirection.rtl,
        build: (context) {
          return pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text("تقرير السلة", style: pw.TextStyle(font: arabicFont, fontSize: 24, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 16),
                _buildField("رقم السلة", data['cart_number'], arabicFont),
                _buildField("اسم المتجر", data['store_name'], arabicFont),
                _buildField("عدد العملاء", data['client_count'], arabicFont),
                _buildField("تاريخ التسليم", data['delivery_datetime'], arabicFont),
                _buildField("تاريخ التحميل", data['upload_datetime'], arabicFont),
                _buildField("معرف المندوب", data['agent_id'], arabicFont),
                pw.Divider(),
                _buildField("الإجمالي الكلي (ريال يمني)", totalPrice.toStringAsFixed(2), arabicFont),
              ],
            ),
          );
        },
      ),
    );

    return pdf.save();
  }

  pw.Widget _buildField(String label, dynamic value, pw.Font font) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Text(
        "$label: ${value ?? 'غير متوفر'}",
        style: pw.TextStyle(font: font, fontSize: 16),
      ),
    );
  }
}

