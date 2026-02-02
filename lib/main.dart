import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';

// ฟังก์ชัน main - จุดเริ่มต้นของแอป
void main() async {
  // เตรียม Flutter ให้พร้อมทำงานก่อน
  WidgetsFlutterBinding.ensureInitialized();

  // เริ่มต้น Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // รันแอป
  runApp(const MyApp());
}

/// Widget หลัก - จัดการธีมและการตั้งค่าทั่วไป
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Snack Shop',
      debugShowCheckedModeBanner: false, // ซ่อนแถบ Debug
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal, // สีหลักของแอป
        ),
        useMaterial3: true, // ใช้ Material Design 3
      ),
      home: const MyHomePage(title: 'Snack Shop'),
    );
  }
}

/// หน้าหลัก - แสดงฟอร์มและรายการขนม
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  // Controllers สำหรับดึงข้อมูลจาก TextField
  final _snackNameCtrl = TextEditingController();
  final _snackGenreCtrl = TextEditingController();
  final _snackPriceCtrl = TextEditingController();

  /// ฟังก์ชันเพิ่มขนมลง Firestore
  void addSnack() async {
    String name = _snackNameCtrl.text;
    String genre = _snackGenreCtrl.text;
    String price = _snackPriceCtrl.text;

    // ตรวจสอบว่ากรอกข้อมูลครบหรือไม่
    if (name.isEmpty || genre.isEmpty || price.isEmpty) {
      // แสดงข้อความแจ้งเตือน
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('กรุณากรอกข้อมูลให้ครบทุกช่อง'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      // บันทึกข้อมูลลง Firestore
      await FirebaseFirestore.instance.collection('Snacks').add({
        'SnackName': name,
        'SnackGenre': genre,
        'SnackPrice': price,
      });

      // ล้างข้อมูลใน TextField
      _snackNameCtrl.clear();
      _snackGenreCtrl.clear();
      _snackPriceCtrl.clear();

      // แสดงข้อความสำเร็จ
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('เพิ่ม $name สำเร็จ!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      // แสดงข้อความ Error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('เกิดข้อผิดพลาด: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // แถบด้านบน
      appBar: AppBar(
        title: Text(widget.title),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // ===== ส่วนฟอร์มเพิ่มขนม =====
            Card(
              elevation: 4, // ความสูงของเงา
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12), // มุมโค้ง
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // ช่องกรอกชื่อ
                    TextField(
                      controller: _snackNameCtrl,
                      decoration: InputDecoration(
                        labelText: 'ชื่อขนม',
                        prefixIcon: const Icon(Icons.cookie),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // ช่องกรอกประเภท
                    TextField(
                      controller: _snackGenreCtrl,
                      decoration: InputDecoration(
                        labelText: 'ประเภท',
                        prefixIcon: const Icon(Icons.category),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // ช่องกรอกราคา
                    TextField(
                      controller: _snackPriceCtrl,
                      decoration: InputDecoration(
                        labelText: 'ราคา (บาท)',
                        prefixIcon: const Icon(Icons.monetization_on),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      keyboardType: TextInputType.number, // แป้นพิมพ์ตัวเลข
                    ),
                    const SizedBox(height: 16),

                    // ปุ่มเพิ่มขนม
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: addSnack,
                        icon: const Icon(Icons.add),
                        label: const Text('เพิ่มขนม'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ===== หัวข้อรายการขนม =====
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'รายการขนม',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ===== รายการขนมแบบ Grid =====
            Expanded(
              child: StreamBuilder(
                // เชื่อมต่อกับ Firestore แบบ Real-time
                stream: FirebaseFirestore.instance
                    .collection('Snacks')
                    .snapshots(),

                builder: (context, snapshot) {
                  // กำลังโหลดข้อมูล
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  // เกิด Error
                  if (snapshot.hasError) {
                    return Center(
                      child: Text('เกิดข้อผิดพลาด: ${snapshot.error}'),
                    );
                  }

                  // ดึงข้อมูลออกมา
                  final docs = snapshot.data!.docs;

                  // ถ้าไม่มีข้อมูล
                  if (docs.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.shopping_basket_outlined,
                            size: 80,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'ยังไม่มีขนมในรายการ',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  // แสดงข้อมูลเป็น Grid (ตาราง 2 คอลัมน์)
                  return GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, // 2 คอลัมน์
                      crossAxisSpacing: 12, // ระยะห่างแนวนอน
                      mainAxisSpacing: 12, // ระยะห่างแนวตั้ง
                      childAspectRatio: 0.9, // สัดส่วนความกว้าง:สูง
                    ),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final snack = docs[index];
                      final data = snack.data();

                      return InkWell(
                        // เมื่อแตะจะไปหน้ารายละเอียด
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SnackDetailPage(
                                snackData: data,
                                docId: snack.id,
                              ),
                            ),
                          );
                        },

                        // การ์ดแสดงขนม
                        child: Card(
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // ไอคอนขนม
                                Center(
                                  child: Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.teal.shade50,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.fastfood,
                                      size: 40,
                                      color: Colors.teal,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 12),

                                // ชื่อขนม
                                Text(
                                  data['SnackName'] ?? 'ไม่ระบุชื่อ',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),

                                const SizedBox(height: 4),

                                // ประเภทขนม
                                Text(
                                  data['SnackGenre'] ?? '',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade600,
                                  ),
                                ),

                                const Spacer(),

                                // ราคา
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.teal.shade100,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '฿${data['SnackPrice']}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.teal,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// หน้ารายละเอียดขนม
class SnackDetailPage extends StatelessWidget {
  final Map<String, dynamic> snackData; // ข้อมูลขนม
  final String docId; // ID ของ document

  const SnackDetailPage({
    super.key,
    required this.snackData,
    required this.docId,
  });

  /// ฟังก์ชันลบขนม
  Future<void> deleteSnack(BuildContext context) async {
    try {
      await FirebaseFirestore.instance
          .collection('Snacks')
          .doc(docId)
          .delete();

      if (context.mounted) {
        Navigator.pop(context); // กลับหน้าเดิม
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ลบขนมสำเร็จ'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('เกิดข้อผิดพลาด: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // แถบด้านบน
      appBar: AppBar(
        title: const Text('รายละเอียดขนม'),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          // ปุ่มลบ
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () {
              // แสดง Dialog ยืนยัน
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('ยืนยันการลบ'),
                  content: const Text('คุณต้องการลบขนมนี้ใช่หรือไม่?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('ยกเลิก'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        deleteSnack(context);
                      },
                      child: const Text(
                        'ลบ',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          children: [
            // ===== ส่วนบน: ไอคอนขนาดใหญ่ =====
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(40),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.teal.shade300,
                    Colors.teal.shade100,
                  ],
                ),
              ),
              child: const Icon(
                Icons.fastfood_rounded,
                size: 100,
                color: Colors.white,
              ),
            ),

            // ===== ส่วนล่าง: ข้อมูลขนม =====
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ชื่อขนม
                  Center(
                    child: Text(
                      snackData['SnackName'] ?? 'ไม่ระบุชื่อ',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  const SizedBox(height: 30),

                  // การ์ดแสดงประเภท
                  _buildInfoRow(
                    icon: Icons.category,
                    label: 'ประเภท',
                    value: snackData['SnackGenre'] ?? '-',
                  ),

                  const SizedBox(height: 16),

                  // การ์ดแสดงราคา
                  _buildInfoRow(
                    icon: Icons.monetization_on,
                    label: 'ราคา',
                    value: '฿${snackData['SnackPrice'] ?? '0'}',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Widget สร้างแถวข้อมูล
  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // ไอคอน
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.teal.shade100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: Colors.teal,
              size: 28,
            ),
          ),

          const SizedBox(width: 16),

          // ข้อความ
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}