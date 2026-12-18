# Banana Tree Community — Mimari kararlar

Ayrıntılı ve tarihli kayıt "Karar defteri" dokümanında. Burada sunumda savunulacak ana kararların özeti var.
Biçim: **Karar** — Neden — Alternatif (bedeli).

## Mimari

- **Feature-first Clean Architecture** (`features/<özellik>/{domain,data,presentation}`) — Her görev kendi klasöründe; Firebase sadece `data` katmanında. — Katman-first klasörler (bir özelliği anlamak için 3 klasör gezmek gerekir).
- **Cubit (flutter_bloc)** — Ekranlar olay değil eylem çağırıyor (`toggle`, `save`); Bloc'un event sınıfları ek tören olurdu. — Bloc (daha çok kod), Provider/ChangeNotifier (test ve durum ayrımı zayıf).
- **Manuel DI, composition root `main.dart`** — Somut sınıflar tek yerde birbirine bağlanıyor, `RepositoryProvider.value` ile dağıtılıyor. — get_it (global erişim, ek paket).
- **Usecase'ler ince** — İş kuralı olanlar (UpdateProfile, CreatePost, RegisterUser) doğrulama yapıyor; diğerleri tek satır. Cubit'ler Firestore'u hiç tanımıyor. — Cubit'ten repository çağırmak (iş kuralları dağılır).

## Tasarım sistemi (R1)

- **Token sınıfları: AppColors / AppSpacing / AppRadius / AppTypography + AppTheme** — Ekranlarda renk kodu, rastgele boşluk ve köşe değeri yok; görünüm tek yerden değişiyor. — Sadece `ColorScheme.fromSeed` (marka rengi ve sıcak arka plan kontrol edilemez).
- **Sistem yazı tipi** — Ek paket yok; hiyerarşi boyut ve kalınlıkla kuruldu. — google_fonts (ağ/asset yükü).
- **Ortak widget'lar `core/widgets`** — PrimaryButton, AppTextField, durum widget'ları en az 3 ekranda kullanılıyor ("üç kuralı"). — Her ekranda kopyala-yapıştır (eski `_FeedMessage`, `PasswordField`, `LoadingButton` tekrarları kaldırıldı).
- **Tek açık tema** — Koyu tema istenmedi ve test edilmedi; Ayarlar'da sahte bir seçenek gösterilmiyor. — Yarım bir koyu tema.

## Navigasyon (R3)

- **`StatefulShellRoute.indexedStack`** — Her sekmenin kendi navigator'ı var; sekme değişince kaydırma konumu ve Cubit'ler korunuyor. — `ShellRoute` (sekme değişince sayfa baştan kurulur), elle `IndexedStack` (GoRouter dışında ikinci bir navigasyon durumu).
- **"Oluştur" bir sekme değil, eylem** — Tam ekran `/create-post` açıyor; bitince kullanıcı bulunduğu sekmeye dönüyor. — Oluştur'u dal yapmak (paylaştıktan sonra boş bir form sekmede kalır).
- **Detay sayfaları kök seviyede** (`/posts/:id`, `/users/:uid`, `/settings`, `/edit-profile`) — Alt menünün üstüne açılıyor, geri tuşu doğal çalışıyor; bildirimden de aynı adres açılıyor. — Her dalın altına ayrı kopyalar.
- **Geri tuşu: önce Ana sayfa, sonra çıkış** (`PopScope`, AppShell).

## Veri (R2)

- **Beğeni = `posts/{id}/likes/{uid}` + `likeCount` sayacı, tek transaction** — Kişi başı tek beğeni belge kimliğiyle garanti; sayaç her kartta binlerce belge saymadan okunuyor. Kurallar sayacın sadece ±1 değişmesine ve beğeni belgesiyle birlikte değişmesine izin veriyor. — Gönderide `likedBy` dizisi (1 MB belge sınırı, herkes listeyi görür); Cloud Functions ile sayaç (ek altyapı).
- **İyimser beğeni** — Kalp hemen doluyor; hata olursa geri dönüyor. Sayının gerçek değeri gönderi akışından geliyor, Cubit sadece bekleyen farkı tutuyor. — Sunucuyu beklemek (gecikmeli his).
- **Profil = `users/{uid}`; yeni alanlar (`displayName`, `bio`, `profileImagePath`) isteğe bağlı** — Eski belgelerle geriye dönük uyumlu; okuma null'a dayanıklı. — Ayrı `profiles` koleksiyonu (kayıttaki transaction'ı bozardı).
- **Kullanıcı adı değişimi transaction'da** (yeni adı al + eskisini bırak + profili güncelle) — Kayıttaki benzersizlik garantisi korunuyor; kurallar `getAfter` ile kontrol ediyor. — İstemcide sırayla yazmak (yarış durumu, aynı ad iki kişide).
- **`UserProfile` ≠ `AppUser`** — AppUser "oturumdaki ben" (e-posta, doğrulama); UserProfile herkese görünen profil. Profil kaydedilince `currentUser.reload()` ile AppUser da yenileniyor. — Tek entity (başkasının e-postası profil modelinde dolaşır).
- **`uploadThenWrite` ortak yardımcısı** — Gönderi, maskot ve profil fotoğrafı: üçüncü kullanımda ortak yere çıkarıldı. — Üç kopya.
- **Kullanıcının gönderileri: `where(userId)` + istemcide sıralama** — Bileşik index gerektirmiyor. — `where + orderBy` (Console'da index oluşturmak gerekir).
- **Kullanıcı araması: kullanıcı adı ön eki** — Firestore'un desteklediği tek ucuz arama; ekranda da öyle yazıyor. — Algolia/Typesense (ek servis), tüm kullanıcıları indirip aramak (ölçeklenmez).
- **Bildirim kutusu bellekte** (`NotificationInboxLocalDataSource`) — Sunucuda kullanıcı bildirim listesi yok; olmayan bir arka ucu taklit etmek yerine uygulamanın gerçekten aldığı bildirimler gösteriliyor. — Firestore'da bildirim koleksiyonu (gönderen tarafı da yazmalı: Cloud Functions), yerel veritabanı (ek paket).
- **Aynı bildirimin iki kez girmemesi için FCM `messageId`** — Ön planda gelen bildirime dokunulunca yeni satır değil "okundu" oluyor.

## Ekranlar (R4)

- **Gönderi detayı = gönderi + yorumlar** — Akıştaki yorum ikonu, ızgara ve bildirim aynı sayfayı açıyor. Bağımlılık yönü posts → comments; comments gönderiyi tanımıyor.
- **Paylaş butonu, takipçi sayısı, koyu tema yok** — Gerçekte olmayan özellik gösterilmiyor.
- **Maskot ve geliştirici araçları Ayarlar'da** — Ana sayfa sade kaldı; geliştirici araçları release'te hiç yok (`AppConfig.showDeveloperTools`).
- **Çıkış onaylı ve Ayarlar'da** — Yanlışlıkla çıkış yok; çıkıştan sonra router hesap oluşturma ekranına götürüyor (Daring Duck).

## Açık sorular

- Gönderi silinince yorum ve beğeniler (cascade) — Cloud Functions mı, istemci batch mi?
- Kullanıcı adı değişince eski gönderilerdeki ad — gösterimde profilden okumak mı, Functions ile toplu güncelleme mi?
- Bildirim geçmişinin kalıcı olması gerekiyorsa sunucu tarafı.
