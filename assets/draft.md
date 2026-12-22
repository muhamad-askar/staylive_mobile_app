# **LAPORAN PENGEMBANGAN APLIKASI MOBILE 1** 

ditujukan untuk memenuhi nilai Tugas Besar mata kuliah Pemrograman Mobile 1 Semester Ganjil 2026/2027 

## **Dosen Pengampu:** 

Fachrul Pralienka Bani Muhamad, S.ST., M.Kom. 



## **disusun oleh:** 

<mark>Fulan Fulanah 09030015</mark> 

D4RPL.2X 

# **PROGRAM STUDI D4 REKAYASA PERANGKAT LUNAK JURUSAN TEKNIK INFORMATIKA POLITEKNIK NEGERI INDRAMAYU** 

# **DAFTAR ISI** 

|A.|PENDAHULUAN...................................................................................................3|
|---|---|
|B.|LANGKAH PEMBUATAN........................................................................................4|
|C.|IMPLEMENTASI SHARED PREFERENCES..............................................................5|
|D.|IMPLEMENTASI CRUD MYSQL..............................................................................6|
|E.|IMPLEMENTASI AUTENTIKASI GOOGLE SIGN IN....................................................7|
|F.|IMPLEMENTASI REALTIME PUSH NOTIFICATION FCM............................................8|
|G.|IMPLEMENTASI GLOBAL STATE MANAGEMENT PROVIDER....................................9|
|H.|(**BONUS**) IMPLEMENTASI REALTIME UI WEBSOCKET...........................................10|



<mark>TULIS NAMA LENGKAP ANDA DI SINI (D4RPL.2X)</mark> 

2 

# A. PENDAHULUAN 

Berikan penjelasan mengenai aplikasi apa yang dibuat, tujuan pembuatan aplikasinya untuk apa, fiturnya ada apa saja, aktor penggunanya apa saja, dan semua hal atau informasi yang sekiranya perlu untuk disampaikan, agar ”konteks” dari penjelasan Anda pada bagian-bagian selanjutnya tidak menjadi bias atau kehilangan makna. Jika aplikasi dikerjakan secara berkelompok, maka jelaskan dulu aplikasi secara keseluruhan, lalu jelaskan pekerjaan atau bagian yang menjadi tanggung jawab Anda. 

Sajikan dalam bentuk paragraf. 

Selain itu, pada bagian ini juga dilampirkan gambar akhir tampilan aplikasi yang akan disusun dalam laporan, untuk membantu penyajian pada bagian selanjutnya. 



<!-- Start of picture text -->
Layar 1 Layar 2 Layar 3 Layar 4<br>Tentang apa Tentang apa Tentang apa Tentang apa<br><!-- End of picture text -->



<!-- Start of picture text -->
Layar 5 Layar 6<br>Layar 7<br>dan seterusnya<br>Tentang apa Tentang apa<br><!-- End of picture text -->

<mark>TULIS NAMA LENGKAP ANDA DI SINI (D4RPL.2X)</mark> 

3 

# B. LANGKAH PEMBUATAN 

Pada bagian ini dijelaskan cara, proses, atau langkah-langkah yang dilakukan secara terstruktur, dalam membangun aplikasi yang mengacu pada bagian pendahuluan. Tahapannya dimulai dari inisiasi proyek, instalasi pakcage, pembuatan file kode program, hingga running aplikasi pada perangkat smartphone physical atau virtual (baik dengan cara compile JIT atau AOT). Selain itu, jangan lupa untuk menyertakan bukti langkah-langkah, serta bukti kode programnya. Pastikan bukti yang dilampirkan tetap dapat terbaca dengan jelas. 

|**PARAMETER**||**KAT**<br>|**EGORI**<br>||
|---|---|---|---|---|
||**KURANG**|**CUKUP**|**BAIK**|**SANGAT BAIK**|
|1. Kelengkapan<br>langkah<br>pembuatan<br>aplikasi<br>**(Bobot: 30)**|Banyak langkah yang<br>hilang atau tidak<br>terdokumentasi<br>Tahapan tidak tercatat<br>jelas<br>Proses sulit dipahami|Langkah-langkah ada, tetapi<br>tidak sepenuhnya lengkap<br>Beberapa tahapan utama<br>tidak terdokumentasi<br>Bisa dipahami, tetapi kurang<br>mendetail|Sebagian besar langkah<br>terdokumentasi dengan baik<br>Ada beberapa bagian yang<br>kurang lengkap tetapi tidak<br>mengganggu pemahaman<br>Proses dapat diikuti dengan<br>baik|Semua langkah<br>terdokumentasi lengkap<br>Setiap tahapan dari inisiasi,<br>coding, hingga eksekusi<br>tercatat jelas<br>Proses dapat diikuti tanpa<br>hambatan|
|2. Jumlah UI dan<br>navigasinya<br>**(Bobot: 10)**|UI kurang dari 6 atau tidak<br>ada<br>UI tidak saling terhubung<br>Tidak ada navigasi atau<br>interaksi yang jelas|UI kurang dari 6 tetapi<br>belum terhubung sempurna<br>Ada interaksi antar UI, tetapi<br>masih terdapat masalah<br>navigasi|UI berjumlah 6 dan semua<br>dapat saling terhubung<br>Navigasi antar UI cukup baik<br>dan sesuai fungsinya|UI minimal 6 dan saling<br>terhubung dengan interaksi<br>yang optimal<br>Navigasi antar UI sangat<br>baik dan responsif tanpa<br>kendala|



_*Tabel parameter kategori penilaian ini sengaja disisipkan agar memudahkan proses pencarian informasi penilaian. Selebihnya, tabel ini bisa dihapus saja._ 

<mark>TULIS NAMA LENGKAP ANDA DI SINI (D4RPL.2X)</mark> 

4 

# C. IMPLEMENTASI SHARED PREFERENCES 

Pada bagian ini tidak usah menjelaskan ulang langkah pembuatannya (seperti yang telah dijelaskan pada bagian ”Langkah Pembuatan”), namun fokus pada bagian ini yaitu menjelaskan bagian kode program mana saja (dari file kode program apa saja) yang menerapkan shared preferences, dimulai dari inisiasi shared preferences hingga penyimpanan, pemanggilan, dan/atau penghapusan object shared preferences. Anda juga dapat menjelaskan bagaimana proses atau alur kerja shared preferences pada kode program Anda melalui potongan-potongan kode program. Intinya, buktikan bahwa Anda benar-benar memahami penerapan konsep shared preferences pada aplikasi Anda. 

|**PARAMETER**||**KAT**<br>|**EGORI**<br>||
|---|---|---|---|---|
||**KURANG**|**CUKUP**|**BAIK**|**SANGAT BAIK**|
|3. Implementasi<br>shared<br>preferences<br>**(Bobot: 10)**|Shared Preferences tidak<br>diterapkan dalam aplikasi<br>Tidak ada mekanisme<br>penyimpanan data lokal,<br>sehingga data tidak dapat<br>disimpan atau diakses<br>kembali setelah aplikasi<br>ditutup|Terdapat inisialisasi Shared<br>Preferences, tetapi belum<br>terimplementasi dengan baik<br>Data mungkin dapat<br>disimpan, tetapi proses<br>pengambilan atau<br>penggunaannya dalam<br>aplikasi masih belum<br>optimal atau tidak berfungsi<br>sesuai kebutuhan|Shared Preferences telah<br>diterapkan untuk menyimpan<br>serta mengambil data dengan<br>baik, tetapi tidak bisa<br>menghapus, maupun<br>sebaliknya<br>Bukti dan penjelasan cukup<br>komprehensif dan mendukung<br>klaim implementasi dalam<br>aplikasi|Shared Preferences<br>diterapkan secara optimal<br>dengan fitur penyimpanan,<br>pengambilan, dan<br>penghapusan data yang<br>efisien<br>Bukti dan penjelasan sangat<br>komprehensif menunjukkan<br>bahwa fitur shared<br>preferences berjalan lancar<br>tanpa kendala dan<br>terorganisir dengan baik|



_*Tabel parameter kategori penilaian ini sengaja disisipkan agar memudahkan proses pencarian informasi penilaian. Selebihnya, tabel ini bisa dihapus saja._ 

<mark>TULIS NAMA LENGKAP ANDA DI SINI (D4RPL.2X)</mark> 

5 

# D. IMPLEMENTASI CRUD MYSQL 

Fokus pada bagian ini yaitu menjelaskan bagian kode program mana saja (dari file kode program apa saja) yang menerapkan CRUD MySQL. Anda juga dapat menjelaskan bagaimana CRUD MySQL dapat terjadi pada kode program Anda melalui potongan-potongan kode program. Apabila pada aplikasi yang Anda buat terdapat lebih dari satu proses Create, lebih dari satu proses Read, lebih dari satu proses Update, dan lebih dari satu proses Delete, maka boleh diwakilkan penjelasannya masing-masing dengan satu proses saja. Intinya, buktikan bahwa Anda benar-benar memahami penerapan konsep CRUD MySQL pada aplikasi Anda. 

|**PARAMETER**||**KA**|**TEGORI**||
|---|---|---|---|---|
||**KURANG**|**CUKUP**|**BAIK**|**SANGAT BAIK**|
|4. Implementasi<br>CRUD MySQL<br>**(Bobot: 10)**|Hanya ada 1 operasi dari<br>CRUD yang diterapkan,<br>atau bahkan tidak ada<br>sama sekali<br>Bukti dan penjelasan tidak<br>tersedia atau tidak relevan|Sudah menerapkan 2 dari 4<br>operasi CRUD, tetapi masih<br>belum mencakup semua<br>kebutuhan pengelolaan data<br>Bukti dan penjelasan<br>tersedia, tetapi kurang<br>mendukung klaim yang<br>diberikan|Sudah menerapkan 3 dari 4<br>operasi CRUD, data dikelola<br>dengan cukup baik meskipun<br>masih ada fitur yang perlu<br>ditambahkan<br>Bukti dan penjelasan cukup<br>mendukung klaim yang<br>diberikan|Semua operasi Create, Read,<br>Update, dan Delete<br>diterapkan secara penuh<br>dengan MySQL tanpa<br>kendala<br>Bukti sangat jelas dan<br>menunjukkan hasil eksekusi<br>setiap operasi CRUD<br>berfungsi dengan baik|



_*Tabel parameter kategori penilaian ini sengaja disisipkan agar memudahkan proses pencarian informasi penilaian. Selebihnya, tabel ini bisa dihapus saja._ 

<mark>TULIS NAMA LENGKAP ANDA DI SINI (D4RPL.2X)</mark> 

6 

# E. IMPLEMENTASI AUTENTIKASI GOOGLE SIGN IN 

Fokus pada bagian ini yaitu menjelaskan bagian kode program mana saja (dari file kode program apa saja) yang mendukung penerapan login atau autentikasi menggunakan akun google. Anda juga dapat menjelaskan bagaimana proses autentikasi akun google dapat terjadi pada kode program Anda melalui potongan-potongan kode program. Intinya, buktikan bahwa Anda benarbenar memahami penerapan konsep pemanfaatan firebase untuk keperluan autentikasi pengguna menggunakan akun google di aplikasi Anda. 

|**PARAMETER**||**KAT**<br>|**EGORI**<br>||
|---|---|---|---|---|
||**KURANG**|**CUKUP**|**BAIK**|**SANGAT BAIK**|
|5. Implementasi<br>autentikasi<br>google sign in<br>**(Bobot: 10)**|Tidak ada implementasi<br>Login Google<br>Fitur autentikasi belum<br>diterapkan atau hanya<br>disebutkan tanpa ada bukti|Login Google telah<br>diinisialisasi tetapi belum<br>berjalan dengan baik<br>Misalnya, aplikasi sudah<br>memiliki tombol login,<br>tetapi autentikasi masih<br>gagal atau tidak tersambung<br>ke Firebase<br>Bukti dan penjelasan<br>tersedia tetapi tidak<br>komprehensif dalam<br>menunjukkan keberhasilan<br>login|Login Google telah diterapkan<br>dan berfungsi dengan baik<br>Pengguna bisa masuk dengan<br>akun Google, tetapi masih ada<br>beberapa kendala minor<br>Bukti dan penjelasan cukup<br>komprehensif dalam<br>mendukung keberhasilan login|Login Google diterapkan<br>secara optimal<br>Pengguna bisa masuk<br>dengan akun Google tanpa<br>kendala<br>Terdapat sistem logout yang<br>berjalan dengan baik<br>Bukti dan penjelasan sangat<br>komprehensif dan<br>menunjukkan kelancaran<br>proses autentikasi|



_*Tabel parameter kategori penilaian ini sengaja disisipkan agar memudahkan proses pencarian informasi penilaian. Selebihnya, tabel ini bisa dihapus saja._ 

<mark>TULIS NAMA LENGKAP ANDA DI SINI (D4RPL.2X)</mark> 

7 

# F. IMPLEMENTASI REALTIME PUSH NOTIFICATION FCM 

Fokus pada bagian ini yaitu menjelaskan bagian kode program mana saja (dari file kode program apa saja) yang mendukung penerapan push notification menggunakan firebase (fcm). Anda juga dapat menjelaskan bagaimana proses push notification dapat terjadi pada kode program Anda melalui potongan-potongan kode program. Intinya, buktikan bahwa Anda benar-benar memahami penerapan konsep pemanfaatan firebase untuk keperluan push notification di aplikasi Anda. 

|**PARAMETER**||**KAT**<br>|**EGORI**<br>||
|---|---|---|---|---|
||**KURANG**|**CUKUP**|**BAIK**|**SANGAT BAIK**|
|6. Implementasi<br>push<br>notification<br>FCM<br>**(Bobot: 10)**|Tidak ada implementasi<br>Push Notification Firebase<br>Fitur notifikasi belum<br>dikembangkan atau tidak<br>berfungsi sama sekali<br>Bukti dan penjelasan tidak<br>tersedia atau tidak relevan|Push Notification Firebase<br>telah diinisialisasi tetapi<br>belum berfungsi optimal<br>Misalnya, notifikasi sudah<br>di-setting tetapi tidak selalu<br>terkirim atau diterima<br>Bukti tersedia tetapi kurang<br>menunjukkan keberhasilan<br>notifikasi|Push Notification Firebase<br>telah diterapkan dan dapat<br>dikirim serta diterima dengan<br>baik<br>Notifikasi dikirim ke perangkat<br>tanpa kendala besar, melalui<br>tombol kirim push notification<br>dari firebase<br>Dimungkinkan masih perlunya<br>perbaikan dalam optimasi<br>Bukti cukup jelas dan<br>menunjukkan keberhasilan<br>pengiriman|Push Notification Firebase<br>diterapkan secara optimal<br>Notifikasi dikirim dan<br>diterima dengan sukses<br>dalam berbagai skenario<br>(tidak hanya dikirim manual<br>melalui tombol send push<br>notification di firebase)<br>Bukti dan penjelasan sangat<br>komprehensif menunjukkan<br>sistem notifikasi yang efektif|



_*Tabel parameter kategori penilaian ini sengaja disisipkan agar memudahkan proses pencarian informasi penilaian. Selebihnya, tabel ini bisa dihapus saja._ 

<mark>TULIS NAMA LENGKAP ANDA DI SINI (D4RPL.2X)</mark> 

8 

# G. IMPLEMENTASI GLOBAL STATE MANAGEMENT PROVIDER 

Fokus pada bagian ini yaitu menjelaskan bagian kode program mana saja (dari file kode program apa saja) yang menerapkan Provider atau Package dari Global State Management lainnya. Anda juga dapat menjelaskan bagaimana perubahan state dapat terjadi pada kode program Anda menggunakan global state management melalui potongan-potongan kode program. Intinya, buktikan bahwa Anda benar-benar memahami penerapan konsep Provider atau Global State Management pada aplikasi Anda. 

|**PARAMETER**||**KA**<br>|**TEGORI**<br>||
|---|---|---|---|---|
||**KURANG**|**CUKUP**|**BAIK**|**SANGAT BAIK**|
|7. Implementasi<br>Provider atau<br>Package global<br>state<br>management<br>tertentu<br>**(Bobot: 10)**|Tidak ada pemanfaatan<br>Provider atau Global State<br>Management dalam<br>aplikasi<br>Semua state dikelola<br>secara langsung tanpa<br>menggunakan mekanisme<br>yang memudahkan<br>manajemen state secara<br>global<br>Bukti dan penjelasan tidak<br>tersedia atau tidak relevan|Provider atau Global State<br>Management digunakan<br>tetapi belum bisa berjalan<br>dengan baik<br>State masih belum dapat<br>diperbarui atau digunakan<br>dengan cara yang optimal<br>dalam aplikasi<br>Bukti dan penjelasan<br>tersedia, tetapi kurang<br>mendukung klaim yang<br>diberikan|Minimal ada 1 ChangeNotifier<br>telah diterapkan dalam aplikasi<br>untuk mengelola state secara<br>global<br>Mekanisme pembaruan state<br>berjalan dengan cukup baik,<br>tetapi masih bisa lebih<br>dioptimalkan dalam efisiensi<br>atau struktur kode<br>Bukti dan penjelasan cukup<br>komprehensif dan<br>menunjukkan bahwa state<br>dapat diperbarui|Terdapat lebih dari 1<br>ChangeNotifier dalam<br>aplikasi, untuk memastikan<br>manajemen state yang lebih<br>modular dan efisien<br>Logika pembaruan state<br>sudah terstruktur dengan<br>baik, dan setiap<br>ChangeNotifier memiliki<br>peran yang jelas dalam<br>mengelola bagian tertentu<br>dari aplikasi<br>Bukti dan penjelasan sangat<br>komprehensif menunjukkan<br>pengelolaan state yang<br>efektif|



_*Tabel parameter kategori penilaian ini sengaja disisipkan agar memudahkan proses pencarian informasi penilaian. Selebihnya, tabel ini bisa dihapus saja._ 

<mark>TULIS NAMA LENGKAP ANDA DI SINI (D4RPL.2X)</mark> 

9 

# H. ( **BONUS** ) IMPLEMENTASI REALTIME UI WEBSOCKET 

Bagian ini dapat Anda kosongkan atau biarkan seperti template ini apabila tidak ada pemanfaatan websocket untuk realtime ui. Namun jika ada, maka fokus pada bagian ini yaitu menjelaskan bagian kode program mana saja (dari file kode program apa saja) yang mendukung penerapan realtime ui menggunakan websocket. Anda juga dapat menjelaskan bagaimana proses realtime ui dapat terjadi pada kode program Anda melalui potongan-potongan kode program. Intinya, buktikan bahwa Anda benar-benar memahami penerapan konsep pemanfaatan webscoket untuk keperluan realtime ui di aplikasi Anda. 

|**PARAMETER**||**KAT**<br>|**EGORI**<br>||
|---|---|---|---|---|
||**KURANG**|**CUKUP**|**BAIK**|**SANGAT BAIK**|
|8. Implementasi<br>websocket pada<br>realtime ui<br>**(Bonus: +10)**|Tidak ada pemanfaatan<br>websocket dalam aplikasi<br>Aplikasi client yang sama<br>pada perangkat berbeda<br>tidak dapat saling<br>mempengaruhi ui secara<br>realtime<br>Bukti dan penjelasan tidak<br>tersedia atau tidak relevan|Webscoket digunakan tetapi<br>belum bisa berjalan dengan<br>baik<br>UI masih belum dapat<br>diperbarui secara realtime<br>dari trigger aplikasi client<br>pada perangkat berbeda<br>Bukti dan penjelasan<br>tersedia, tetapi kurang<br>mendukung klaim yang<br>diberikan|Minimal ada 1 layar yang ui-<br>nya disajikan secara realtime<br>pada aplikasi<br>Mekanisme penyajian tampilan<br>ui secara realtime berjalan<br>cukup baik, tetapi masih bisa<br>lebih dioptimalkan dalam<br>fungsionalitas, maupun<br>efisiensi atau struktur kodenya<br>Bukti dan penjelasan cukup<br>komprehensif dan<br>menunjukkan bahwa ui dapat<br>diperbarui secara realtime|Terdapat lebih dari 1 layar<br>aplikasi yang ui-nya<br>disajikan secara realtime (di-<br>trigger dari aplikasi client<br>pada perangkat berbeda)<br>Mekanisme penyajian<br>tampilan ui secara realtime<br>dijelaskan secara<br>komprehensif pada setiap<br>layar<br>Bukti dan penjelasan sangat<br>komprehensif menunjukkan<br>penggunaan webscoket<br>untuk realtime ui yang<br>efektif|



_*Tabel parameter kategori penilaian ini sengaja disisipkan agar memudahkan proses pencarian informasi penilaian. Selebihnya, tabel ini bisa dihapus saja._ 

<mark>TULIS NAMA LENGKAP ANDA DI SINI (D4RPL.2X)</mark> 

10 

