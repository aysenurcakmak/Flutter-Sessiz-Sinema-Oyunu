# Sessiz Sinema Oyunu (Flutter & SQLite)

Mobil Programlama dersi kapsamında geliştirdiğim bu proje, Flutter ve Dart kullanarak hazırladığım bir film tahmin oyunudur. Projedeki temel amacım, sadece arayüz tasarlamak değil, aynı zamanda mobil uygulamalarda verilerin kalıcı olarak saklanmasını sağlayan yerel veritabanı (SQLite) yapısını öğrenmek ve uygulamaktı.

## Proje Hakkında

Uygulama, klasik sessiz sinema oyununun dijital bir versiyonudur. Kullanıcıya veritabanından çekilen emojiler gösterilir ve kullanıcıdan bu emojilerin hangi filmi anlattığını tahmin etmesi istenir. Her doğru cevapta skor artar ve yeni bir soru rastgele olarak getirilir.

## Teknik Detaylar ve Öğrendiklerim

Bu projeyi geliştirirken aşağıdaki teknik yapıları kullandım:

1. SQLite ve Veri Kalıcılığı:
Uygulamadaki film verilerini (film isimleri ve emojiler) kodun içine gömmek yerine, cihazda oluşturduğum yerel bir veritabanında saklamayı tercih ettim. Bunun için `sqflite` kütüphanesini kullandım. Bu sayede veriler uygulama kapansa bile kaybolmuyor ve yönetilebilir hale geliyor.

2. Singleton Tasarım Deseni:
Veritabanı bağlantısını yöneten `DatabaseHelper` sınıfını Singleton yapısında tasarladım. Böylece uygulamanın her yerinden veritabanına tek bir nesne üzerinden kontrollü erişim sağladım.

3. Asenkron Programlama:
Veritabanı okuma ve yazma işlemleri zaman alabileceği için ana akışı (UI) dondurmamak adına `Future`, `async` ve `await` yapılarını kullandım.

4. Oyun Algoritması:
Kullanıcıya her defasında farklı sorular gelmesi için `Random` sınıfını kullanarak listeyi karıştıran (shuffle) bir algoritma kurdum. Ayrıca şıklarda doğru cevabın yanına rastgele yanlış cevapların yerleştirilmesini sağladım.

## Kurulum

Projeyi kendi bilgisayarınızda incelemek isterseniz:

1. Projeyi bilgisayarınıza indirin (git clone).
2. Terminalde `flutter pub get` komutunu çalıştırarak sqflite ve path kütüphanelerinin yüklenmesini sağlayın.
3. Bir emülatör veya fiziksel cihaz bağlayarak `flutter run` komutuyla çalıştırın.

## Uygulama Ekran Görüntüsü
<img width="1410" height="736" alt="image" src="https://github.com/user-attachments/assets/5d3878bd-10be-4eb5-b2d7-55428212562e" />
