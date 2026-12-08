# Economic Tycoon (Flutter)

SwiftUI projesinin (`economic`) Flutter'a modüler dönüşümü.

## Faz 1 (Çekirdek) İçeriği
- **Dokunmatik Terminal (Clicker):** Çoklu dokunma destekli `Dokun & Kazan`, %10 kritik vuruş (2x–3x), seviye kilitli tıklama gücü yükseltme (`1x` ve ilerleme çubuğu), uçan `+₺` parçacıkları ve titreşim (haptic).
- **Fintech Kart (`ModernFintechCardView`):** 15 seviye + sonsuz seviye dinamik renk/gradyan teması, holografik parlama, canlı al/sat rozeti, sonraki hedef ilerleme çubuğu ve nakit/portföy özeti.
- **Piyasa & Borsa Motoru (`EconomyEngine`):** Döviz (USD, EUR, Altın), 5 Hisse (NovaTech, AselTek, SkyTurk, AkFinans, EnerjiSA) ve 3 Yatırım Fonu. Piyasa trendleri (Boğa, Ayı, Stagflasyon, Dengeli), Merkez Bankası müdahale dalgaları, likidite/talep havuzu, spread ve ortalama maliyet / kâr-zarar (P&L).
- **Canlı Grafikler:** Sparkline (`MiniChartView`) ve dokunarak fiyat incelemeli etkileşimli grafik (`AdvancedChartView`).
- **Parodi Haberler & Takvim:** Elvan Mask, Donald Trumpet, Jorj Powell, Warren Buffeti parodi bildirimleri (toast + haber akışı modalı) ve oyun içi saat/takvim + hız çarpanı (`1x`, `2x`, `5x`).
- **Kalıcı Kayıt:** `SharedPreferences` ile otomatik kayıt.

## GitHub Actions ile APK Alma
1. GitHub'da yeni bir repo oluştur ve bu klasörün içindeki tüm dosyaları (`.github` klasörü dahil) repoya yükle (`git push` veya tarayıcıdan).
2. Repoda **Actions** sekmesine gir → **Build Android APK** workflow'unun bitmesini bekle (~2–3 dk).
3. En alttaki **Artifacts** bölümünden **`economic-tycoon-apk`** dosyasını indir, içindeki `app-release.apk` dosyasını Android telefonuna kur.
