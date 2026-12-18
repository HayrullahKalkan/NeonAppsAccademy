# Banana Tree Community — Proje durumu

Son güncelleme: Yeniden tasarım (R1–R5).

## Altı görevin durumu

| Görev | Nerede | Durum |
|---|---|---|
| Banana Tree Community (Auth + Firestore + Storage akışı, yorumlar) | Ana sayfa, Gönderi oluştur, Gönderi detayı | Çalışıyor. Akış en yeni önce ve canlı. Gönderi detayında yorumlar var. |
| Chasing Legends (maskot) | Ayarlar → Takım maskotu | Çalışıyor. Seç → yükle → URL ekranı → "Download Mascot Photo" ile galeriye kaydetme. |
| Hidden Image of Eurovision (Remote Config) | Ana sayfanın en üstündeki banner | Çalışıyor. `home_title`, `home_year`, `banner_image_url`, `is_banner_hidden` (varsayılan false). Canlı güncelleme var. |
| Martian Crashlytics | Ayarlar → Geliştirici araçları (sadece debug) | Çalışıyor. Fatal crash + non-fatal. Release derlemede route yok. |
| Daring Duck Auth | Kayıt / Giriş / Doğrulama / Şifre sıfırlama / E-posta linki | Çalışıyor. Çıkış Ayarlar'da (onaylı); çıkıştan sonra hesap oluşturma ekranı açılır. |
| Etheria FCM | Bildirim izni, `all_citizens` topic, Bildirimler sekmesi | Çalışıyor. Ön plan / arka plan / kapalı. Yüksek öncelikli uyarılar ayrı kanalda. Bildirime dokununca gönderi açılır. |

## Bu turda eklenenler

- Tasarım sistemi: `AppColors`, `AppSpacing`, `AppRadius`, `AppTypography`, `AppTheme` (Material 3, açık tema).
- Ortak widget'lar: `UserAvatar`, `PrimaryButton`, `AppTextField` (şifre göster/gizle), `LoadingIndicator`, `EmptyStateWidget`, `ErrorStateWidget`, `AppNetworkImage`, `showAppSnackBar`.
- Alt menü: `StatefulShellRoute.indexedStack` + `AppBottomNavigationBar`. Sekmeler: Ana sayfa, Keşfet, Oluştur (eylem), Bildirimler, Profil.
- Profil özelliği (`features/profile`): profil, düzenleme (görünen ad, kullanıcı adı, biyografi), profil fotoğrafı (Storage), gönderi ızgarası, başka kullanıcıların profili.
- Beğeniler: `posts/{id}/likes/{uid}` ve `likeCount` sayacı tek transaction'da. Akışta iyimser güncelleme, görsele çift dokunarak beğenme.
- Keşfet: kullanıcı adına göre arama (ön ek) + son gönderilerin ızgarası.
- Gönderi detayı: gönderi + yorumlar + altta sabit yorum alanı. Eski `/posts/:id/comments` sayfasının yerini aldı.
- Bildirim kutusu: bu oturumda alınan bildirimler, okunmamış rozeti.
- Ayarlar: hesap bilgisi, maskot, bildirim bilgisi, uygulama bilgisi, geliştirici araçları (debug), çıkış.
- Ortak "yükle → yaz → başarısızsa geri al" yardımcısı (`uploadThenWrite`). Gönderi, maskot ve profil fotoğrafı bunu kullanıyor.
- Firestore ve Storage kuralları `firebase/` klasöründe.

## Kod kalitesi turu (mentor gereksinimleri)

- **Her Dart dosyasında tek ana widget.** Önceden 20 dosyada birden fazla widget vardı; şimdi 0. Sayfalar sadece Cubit kurar ve ekranı bölümlerden birleştirir. Bölümler `presentation/widgets/` altında, her biri kendi dosyasında.
- **Tekrarlanan arayüz ortak bileşene taşındı** (`core/`):
  - `pickGalleryImage`: 3 sayfadaki ImagePicker kodu,
  - `showConfirmDialog`: çıkış ve çökertme onayı,
  - `CopyableTextBox`: maskot URL'si ve FCM token'ı,
  - `UploadProgressBar`: gönderi ve maskot yükleme çubuğu,
  - `SelectedImagePreview`: gönderi ve maskot önizlemesi,
  - `BrandLogo`: açılış, giriş ekranları ve ana sayfa başlığı,
  - `LoadingIndicator` / `EmptyStateWidget` / `ErrorStateWidget`: her biri kendi dosyasında.
- **Yorum listesi comments özelliğine taşındı** (`CommentsSliver`); gönderi detayı onu sadece kullanıyor.
- **Sınır kontrolleri:** presentation ve domain katmanlarında Firebase importu yok; image_picker sadece `core/gallery`'de; presentation hiçbir `data/` dosyasını import etmiyor. Bu turda `data/` altında hiçbir dosya değişmedi.
- **En büyük dosya:** 212 satır (`auth_remote_data_source.dart`, veri katmanı). En büyük sayfa: 154 satır (profil düzenleme formu).

## Firebase'de yapılması gerekenler

1. `firebase/firestore.rules` dosyasının tamamını Console → Firestore → Rules'a yapıştır ve yayınla. Beğeniler ve profil düzenleme yeni kurallar olmadan **izin hatası** verir.
2. `firebase/storage.rules` dosyası öncekiyle aynı mantıkta (profile_images zaten vardı). Yine de karşılaştırıp yapıştırmak iyi olur.
3. Yeni index gerekmiyor: kullanıcının gönderileri tek eşitlik filtresiyle okunuyor, kullanıcı araması tek alan sıralamasıyla yapılıyor.

## Bilinen sınırlar (bilerek bırakıldı)

- **Bildirim kutusu sadece bu oturumu gösterir.** Sunucuda kullanıcıya ait bildirim listesi yok (FCM topic). Uygulama kapalıyken gelip dokunulmayan bildirimler Dart koduna ulaşmadığı için listede görünmez.
- **Kullanıcı adı değişince eski gönderi ve yorumlarda eski ad kalır.** Ad, yazıldığı anda gönderiye kopyalanıyor (denormalizasyon). Hepsini güncellemek Cloud Functions gerektirir.
- **Gönderi silme arayüzü yok.** Kurallar sahibine izin veriyor ama yorum ve beğenilerin de silinmesi (cascade) çözülmedi.
- **Arama sadece kullanıcı adının başına göre.** Firestore'da tam metin arama yok; gönderi açıklamasında arama yapılmıyor.
- **Koyu tema yok.** Uygulama tek açık temayla tasarlandı; Ayarlar'da tema seçeneği gösterilmiyor.
- **Paylaş butonu yok.** Gerçek bir paylaşım akışı (derin link) olmadığı için eklenmedi.
- **Takipçi / takip sayısı yok.** Uygulamada takip özelliği yok; uydurma sayı gösterilmiyor.
- **Görseller kare kırpılıyor** (akışta ve ızgarada 1:1). Görselin gerçek oranı Firestore'da saklanmıyor.

## Doğrulama

- Kod yazılan ortamda Flutter ve emülatör yok. Orada sadece statik kontroller yapıldı: import hedefleri, parantez dengesi, kullanılmayan import.
- **Yerleşim testleri (`test/ui/screen_layout_test.dart`):** 18 ekran (13'ü veriyle, 4'ü boş hâliyle, artı alt menü), 4 koşulda çiziliyor:
  - küçük telefon (320×568),
  - büyük yazı (%130),
  - küçük telefon + büyük yazı,
  - klavye açık.
  Çentik ve gezinme çubuğu boşlukları da simüle ediliyor. Taşma (overflow) olursa test başarısız olur.
- Bu testler emülatörün yerini tutmaz: gerçek görseller, Firebase, izin pencereleri ve geri tuşu davranışı sadece cihazda görülür. Aşağıdaki protokol bunun için.
- `android/app/build.gradle.kts` içindeki `compileSdk = 37` satırı kalmalı (flutter_local_notifications istiyor).

## Emülatör kontrol protokolü

Hazırlık:
1. Android Studio → Device Manager'da iki emülatör: küçük ekran (ör. Pixel 4a, API 34) ve büyük ekran (Pixel 8 Pro). Hareketle gezinme (gesture navigation) açık olsun.
2. `flutter run` ile başlat. Terminali açık tut: taşma olduğunda logda `A RenderFlex overflowed by …` satırı çıkar ve ekranda sarı-siyah şerit görünür.
3. İkinci hesap için ikinci bir emülatör ya da gerçek telefon (beğeni ve yorumların canlı güncellenmesini görmek için).

Her ekranda bakılacaklar (sarı-siyah şerit, kesik metin, durum çubuğunun ya da alt çubuğun altına giren içerik):
- Emülatör Ayarlar → Ekran → Yazı tipi boyutu **en büyük**. Tüm ekranları bir tur gez.
- Yatay çevir (rotate): özellikle Ana sayfa, Gönderi detayı, Profil.
- Klavye: Kayıt, Giriş, Gönderi oluştur, Gönderi detayındaki yorum alanı, Profili düzenle, Keşfet araması. Yazılan alan klavyenin üstünde kalmalı; alt menü klavyeyle birlikte yukarı fırlamamalı.

Navigasyon:
- Alt menüde her sekmeye geç, Ana sayfada aşağı kaydır, başka sekmeye geçip dön: kaydırma konumu korunmalı.
- Aynı sekmeye ikinci kez dokun: sekmenin başına dönmeli.
- Keşfet / Bildirimler / Profil'deyken geri tuşu (ya da kenardan kaydırma): önce Ana sayfaya dönmeli, Ana sayfada uygulamadan çıkmalı.
- Gönderi detayı, başka kullanıcının profili, Ayarlar, Maskot: alt menü görünmemeli; geri tuşu açıldığı sekmeye döndürmeli.
- Gönderi oluştururken yükleme sürerken geri tuşu çalışmamalı.
- Çıkış yap → hesap oluşturma ekranı; geri tuşu uygulamaya geri sokmamalı.
- Uygulama kapalıyken `postId` verili bildirime dokun: giriş sonrası gönderi detayı açılmalı, geri tuşu Ana sayfaya dönmeli.

Sorun bulursan: ekran görüntüsü + terminaldeki hata satırı + hangi ekranda ve hangi koşulda (yazı boyutu, klavye, yatay) olduğu.

## Cihazda elle test listesi

1. Kayıt → doğrulama → giriş → "Login Successful" mesajı.
2. Alt menüde sekme değiştir: akıştaki kaydırma konumu korunmalı.
3. Gönderi oluştur: fotoğraf seç / değiştir / kaldır, açıklama, ilerleme, başarı mesajı.
4. Beğen ve çift dokun: sayı hemen değişmeli; ikinci cihazda da güncellenmeli.
5. Gönderi detayında yorum yaz: klavye yorum alanını örtmemeli.
6. Profil → Profili düzenle: fotoğraf, ad, kullanıcı adı, biyografi. Alınmış bir kullanıcı adı hata vermeli.
7. Keşfet: kullanıcı adı ara, sonuçtan profile git.
8. Console'dan bildirim gönder (ön plan, arka plan, kapalı). Bildirimler sekmesinde rozet ve liste görünmeli. `postId` verisiyle gönderilen bildirim gönderiyi açmalı.
9. Remote Config'te `is_banner_hidden = true`: banner görseli kaybolmalı.
10. Ayarlar → Geliştirici araçları → çökert. Yeniden aç ve Crashlytics paneline bak.
11. Ayarlar → Takım maskotu → yükle → Download Mascot Photo.
12. Ayarlar → Çıkış yap → hesap oluşturma ekranı.
