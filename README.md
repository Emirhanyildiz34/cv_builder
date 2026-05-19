# CV Builder Mobile 🚀

CV Builder, kullanıcıların profesyonel özgeçmişlerini kolayca oluşturmalarını, yönetmelerini ve düzenlemelerini sağlayan, modern bir Flutter mobil uygulamasıdır.

## 🌟 Öne Çıkan Özellikler

- 🤖 **Yapay Zeka Destekli LinkedIn Entegrasyonu**: LinkedIn profil linkinizi girerek özgeçmiş verilerinizi saniyeler içinde otomatik olarak çekebilir ve CV'nize aktarabilirsiniz. (Python tabanlı FastAPI & DrissionPage arka uç ile desteklenir).
- ✏️ **Detaylı Manuel CV Düzenleme**: İş deneyimlerinden eğitim bilgilerine, yeteneklerden sertifika ve gönüllülük çalışmalarına kadar tüm verilerinizi detaylıca ekleyin ve düzenleyin.
- 🌐 **Yapay Zeka ile Çoklu Dil Çevirisi (Gemini API)**: CV'nizi tek tıklamayla İngilizce, Almanca gibi farklı dillere çevirin.
- 🎨 **Modern ve Etkileyici UI/UX (Glassmorphism)**: Bulanık cam efektli (glassmorphism) modern bir arayüz ve yumuşak geçiş animasyonlarıyla benzersiz bir kullanıcı deneyimi yaşayın.
- 🔐 **Kullanıcı Kimlik Doğrulama**: E-posta ve şifre ile güvenli giriş ve kayıt sistemi.
- ☁️ **Bulut Tabanlı Senkronizasyon**: Verileriniz arka planda Supabase veritabanında güvenle saklanır, istediğiniz zaman dilediğiniz cihazdan erişebilirsiniz.

## 🛠️ Kullanılan Teknolojiler

- **Mobil Frontend**: Flutter & Dart
- **State Management & API Yönetimi**: HTTP tabanlı özelleştirilmiş API Service yapısı
- **Backend (API)**: Python, FastAPI
- **Veritabanı**: Supabase (PostgreSQL)
- **Veri Kazıma & Otomasyon**: DrissionPage (LinkedIn Scraper)
- **Tasarım Konsepti**: Glassmorphism, Material Design 3

## 📸 Ekran Görüntüleri

| Giriş Ekranı | Dashboard (Panel) | CV Detay Ekranı | CV Düzenleme |
| :---: | :---: | :---: | :---: |
| *(Görseller buraya eklenebilir)* | *(Görseller buraya eklenebilir)* | *(Görseller buraya eklenebilir)* | *(Görseller buraya eklenebilir)* |

## 🚀 Kurulum ve Çalıştırma

Projeyi yerel ortamınızda çalıştırmak için aşağıdaki adımları izleyin:

### Gereksinimler
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Sürüm 3.x ve üzeri)
- Android Studio / VS Code
- Arka Uç (Backend) Sunucusu (FastAPI projesinin çalışır durumda olması gerekir)

### Adımlar

1. **Depoyu klonlayın**:
   ```bash
   git clone https://github.com/Emirhanyildiz34/cv_builder.git
   cd cv_builder
   ```

2. **Bağımlılıkları yükleyin**:
   ```bash
   flutter pub get
   ```

3. **Çevre Değişkenlerini (Env) Ayarlayın**:
   Proje ana dizininde bir `.env` dosyası oluşturun ve içerisine backend bağlantı adresinizi ekleyin.
   ```env
   API_BASE_URL=http://10.0.2.2:8000  # Android Emulator için
   # veya
   # API_BASE_URL=http://127.0.0.1:8000 # iOS/Web için
   ```

4. **Uygulamayı başlatın**:
   ```bash
   flutter run
   ```

## 📂 Proje Yapısı

```text
lib/
├── main.dart                  # Uygulama başlangıç noktası
├── screens/                   # UI Ekranları (Dashboard, Login, CV Detay, vb.)
├── services/                  # Arka uç ile haberleşen API Servisleri
├── widgets/                   # Tekrar kullanılabilir ortak arayüz bileşenleri (Glassmorphism vb.)
└── utils/                     # Yardımcı fonksiyonlar ve araçlar
```

## 🤝 Katkıda Bulunma

1. Bu depoyu "fork"layın
2. Yeni bir özellik dalı (branch) oluşturun (`git checkout -b feature/YeniOzellik`)
3. Değişikliklerinizi commit'leyin (`git commit -m 'Yeni özellik eklendi'`)
4. Dalınızı (branch) gönderin (`git push origin feature/YeniOzellik`)
5. Bir Pull Request açın

## 📝 Lisans

Bu proje MIT Lisansı altında lisanslanmıştır.
