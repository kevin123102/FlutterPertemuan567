import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> logout() async {
    try {
      await FirebaseAuth.instance.signOut();

      Fluttertoast.showToast(
        msg: "Berhasil logout",
      );
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Logout gagal",
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user =
        FirebaseAuth.instance.currentUser;

    final email =
        user?.email ?? "Tidak diketahui";

    final username =
        email.split('@').first;

    return Scaffold(
      backgroundColor:
          const Color(0xFFF4F6FA),

      body: SafeArea(
        child: SingleChildScrollView(
          padding:
              const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 20,
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              // HEADER
              Row(
                mainAxisAlignment:
                    MainAxisAlignment
                        .spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                    children: [
                      Text(
                        "Halo, $username 👋",
                        style:
                            const TextStyle(
                          fontSize: 28,
                          fontWeight:
                              FontWeight
                                  .bold,
                        ),
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                      Text(
                        "Selamat datang kembali",
                        style: TextStyle(
                          color: Colors
                              .grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  CircleAvatar(
                    radius: 28,
                    backgroundColor:
                        const Color(
                      0xFF4F46E5,
                    ),
                    child: const Icon(
                      Icons.person,
                      color:
                          Colors.white,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // PROFILE CARD
              Container(
                padding:
                    const EdgeInsets.all(
                  20,
                ),
                decoration:
                    BoxDecoration(
                  gradient:
                      const LinearGradient(
                    colors: [
                      Color(0xFF4F46E5),
                      Color(0xFF6366F1),
                    ],
                  ),
                  borderRadius:
                      BorderRadius.circular(
                    25,
                  ),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 35,
                      backgroundColor:
                          Colors.white24,
                      child: Icon(
                        Icons.person,
                        size: 40,
                        color:
                            Colors.white,
                      ),
                    ),
                    const SizedBox(
                      width: 15,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,
                        children: [
                          const Text(
                            "Akun Login",
                            style:
                                TextStyle(
                              color: Colors
                                  .white70,
                            ),
                          ),
                          const SizedBox(
                              height: 5),
                          Text(
                            email,
                            style:
                                const TextStyle(
                              color: Colors
                                  .white,
                              fontSize:
                                  16,
                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              const Text(
                "Aktivitas",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              Row(
                children: [
                  Expanded(
                    child: buildInfoCard(
                      title:
                          "Login Hari Ini",
                      value: "1x",
                      icon:
                          Icons.login,
                    ),
                  ),
                  const SizedBox(
                    width: 15,
                  ),
                  Expanded(
                    child: buildInfoCard(
                      title:
                          "Status",
                      value: "Aktif",
                      icon:
                          Icons.verified,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              const Text(
                "Quick Menu",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              buildMenuTile(
                icon:
                    Icons.person_outline,
                title: "Profil Saya",
                subtitle:
                    "Lihat informasi akun",
              ),

              buildMenuTile(
                icon:
                    Icons.settings,
                title: "Pengaturan",
                subtitle:
                    "Atur preferensi aplikasi",
              ),

              buildMenuTile(
                icon:
                    Icons.help_outline,
                title: "Bantuan",
                subtitle:
                    "Pusat bantuan aplikasi",
              ),

              const SizedBox(height: 35),

              SizedBox(
                width: double.infinity,
                height: 55,
                child:
                    ElevatedButton.icon(
                  onPressed: logout,
                  style:
                      ElevatedButton
                          .styleFrom(
                    backgroundColor:
                        Colors.red,
                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius
                              .circular(
                        18,
                      ),
                    ),
                  ),
                  icon: const Icon(
                    Icons.logout,
                    color:
                        Colors.white,
                  ),
                  label: const Text(
                    "Logout",
                    style:
                        TextStyle(
                      fontSize: 18,
                      color:
                          Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildInfoCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding:
          const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(
          22,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey
                .withOpacity(0.08),
            blurRadius: 10,
            offset:
                const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 35,
            color:
                const Color(0xFF4F46E5),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight:
                  FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: TextStyle(
              color:
                  Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildMenuTile({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      margin:
          const EdgeInsets.only(
        bottom: 15,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(
          20,
        ),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              const Color(
            0xFFEDE9FE,
          ),
          child: Icon(
            icon,
            color:
                const Color(
              0xFF4F46E5,
            ),
          ),
        ),
        title: Text(title),
        subtitle:
            Text(subtitle),
        trailing:
            const Icon(
          Icons.arrow_forward_ios,
          size: 18,
        ),
      ),
    );
  }
}