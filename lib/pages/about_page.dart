import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5E6D3), // Warna krem yang hangat
      appBar: AppBar(
        title: const Text(
          'Tentang Kami',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF8B4513), // Warna coklat roti
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header dengan logo/gambar toko
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                gradient: const LinearGradient(
                  colors: [Color(0xFFD2691E), Color(0xFF8B4513)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.3),
                    spreadRadius: 2,
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.bakery_dining,
                    size: 80,
                    color: Colors.white,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Roti Barokah',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Kelezatan dalam Setiap Gigitan',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Deskripsi Toko
            _buildSectionCard(
              icon: Icons.store,
              title: 'Tentang Toko Kami',
              content:
                  'Roti Barokah adalah toko roti andalan keluarga yang telah berdiri sejak 2015. '
                  'Kami berkomitmen untuk menyajikan roti berkualitas tinggi dengan '
                  'resep tradisional yang telah diwariskan turun-temurun. Setiap produk kami '
                  'dibuat dengan bahan-bahan pilihan dan cinta untuk memberikan pengalaman '
                  'kuliner terbaik bagi pelanggan.',
            ),

            const SizedBox(height: 20),

            // Visi Misi
            _buildSectionCard(
              icon: Icons.visibility,
              title: 'Visi & Misi',
              content:
                  'Visi: Menjadi toko roti terpercaya yang menghadirkan kelezatan dan '
                  'kehangatan dalam setiap produk.\n\n'
                  'Misi: Menyediakan produk roti dan kue berkualitas tinggi dengan '
                  'pelayanan ramah dan harga terjangkau untuk semua kalangan.',
            ),

            const SizedBox(height: 20),

            // Produk Unggulan
            _buildSectionCard(
              icon: Icons.star,
              title: 'Produk Unggulan',
              content:
                  '• Roti Tawar Premium\n'
                  '• Croissant Butter\n'
                  '• Kue Ulang Tahun Custom\n'
                  '• Donat Glaze\n'
                  '• Roti Manis Aneka Rasa\n'
                  '• Kue Kering Lebaran',
            ),

            const SizedBox(height: 20),

            // Lokasi & Kontak
            _buildSectionCard(
              icon: Icons.location_on,
              title: 'Lokasi & Kontak',
              content:
                  'Alamat: Jl. Sumurbroto 1 No. 25, Banyumanik, Semarang\n'
                  'Telepon: (024) 123-4567\n'
                  'WhatsApp: 0895-1779-9089\n'
                  'Email: bakery_store@gmail.com\n\n'
                  'Jam Operasional:\n'
                  'Senin - Jumat: 06.00 - 21.00\n'
                  'Sabtu - Minggu: 06.00 - 22.00',
            ),

            const SizedBox(height: 20),

            // Tim Kami
            _buildSectionCard(
              icon: Icons.people,
              title: 'Tim Kami',
              content:
                  'Kami memiliki tim berpengalaman yang terdiri dari baker profesional '
                  'dan staf yang ramah. Setiap anggota tim kami berdedikasi untuk '
                  'memberikan produk terbaik dan pelayanan yang memuaskan.',
            ),

            const SizedBox(height: 30),

            // Footer dengan sosial media
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF8B4513).withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  const Text(
                    'Ikuti Kami di Media Sosial',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF8B4513),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildSocialButton(Icons.facebook, 'Facebook'),
                      _buildSocialButton(Icons.camera_alt, 'Instagram'),
                      _buildSocialButton(Icons.chat, 'WhatsApp'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B4513).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: const Color(0xFF8B4513),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF8B4513),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            content,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
              height: 1.5,
            ),
            textAlign: TextAlign.justify,
          ),
        ],
      ),
    );
  }

  Widget _buildSocialButton(IconData icon, String label) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF8B4513),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 24,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF8B4513),
          ),
        ),
      ],
    );
  }
}
