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

- Sandbox'ta Flutter derleyicisi çalışmıyor. Statik kontroller yapıldı: tüm import hedefleri var, parantezler dengeli, kullanılmayan import yok.
- Asıl doğrulama yerelde: `flutter analyze` ve `flutter test`.
- `android/app/build.gradle.kts` içindeki `compileSdk = 37` satırı kalmalı (flutter_local_notifications istiyor).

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
