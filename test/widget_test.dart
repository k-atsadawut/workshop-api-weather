import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workshop2/main.dart';

void main() {
  testWidgets('Weather app loads with title', (WidgetTester tester) async {
    // โหลดแอป
    await tester.pumpWidget(const WeatherApp());

    // ตรวจสอบว่ามี AppBar แสดงชื่อ
    expect(find.text('เช็คสภาพอากาศด้วยพิกัด'), findsOneWidget);

    // ตรวจสอบว่ามี TextField สำหรับ Latitude และ Longitude
    expect(find.byType(TextField), findsNWidgets(2));

    // ตรวจสอบว่ามีปุ่มค้นหา
    expect(find.text('ค้นหาสภาพอากาศ'), findsOneWidget);
  });
}
