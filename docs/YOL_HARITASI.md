# Yol haritası: Eşya seçme sistemi

5 Aralık 2026'da senin isteğinle başladı: "Evdeki eşyaları kütüphanedeki modellerden seçebilelim."

Kararları sana sormadan ben verdim. Beğenmediğin bir şey olursa değiştiririz. Çalışırken bu dosyayı okuyarak ilerliyorum ve biten maddeleri işaretliyorum.

## Verdiğim kararlar

- **Adı:** Oyunda **Furnish** (Döşe). Decorate'in yanında, duraklatma menüsünden açılır.
- **"Yer" mantığı:** Villadaki her eşya yeri (salondaki kanepe, sol koltuk, sehpa, yatak, havuz başındaki şezlonglar…) bir **yer**dir.
  - Her yerin bir türü vardır: kanepe, koltuk, sehpa, yemek sandalyesi, yatak vb.
  - Bir yere sadece kendi türündeki modeller seçilebilir. Kanepe yerine yatak konamaz.
- **Varsayılan değişmez:** Bir şey seçilmedikçe ev bugünkü gibi görünür ("Original"). Kimsenin kaydı ve evi kendiliğinden değişmez.
- **Yerleştirme:**
  - Seçilen model yerin alanına ortalanır ve sırtı duvara döner.
  - Gerçek ölçüsüyle durur; alana sığmıyorsa orantılı küçülür, büzülmez. Halılar alana yayılır.
  - Eşyanın üstündeki süsler (lamba, kitap, laptop) yeni yüksekliğe taşınır.
  - Çarpışma kutusu aynı kalır, oyuncu eşyanın içinden geçmez.
- **Malzeme bağlantısı:**
  - Seçilen her model, dünkü malzeme sistemiyle uyumludur. Panelde "Change materials" düğmesi olur.
  - Malzeme seçimi yer + model çifti için ayrı tutulur. Kanepeyi değiştirip geri dönünce eski renkler geri gelir.
- **Kayıt:** Her ev için yeni bir dosya, `furniture_choices.json`. Dekorasyon kaydıyla aynı güvenlik kuralları geçerli:
  - atomik yazma;
  - `.bak` yedek;
  - bozuk dosyanın üzerine yazılmaz.
- **Dokunulmayacaklar:** buzdolabı (fotoğraflı kapılar), mutfak tezgâhı, anılar, mektuplar, fotoğraflar ve kameralar.
- **Banyo eşyaları** (küvet, klozet, lavabo) türü olan yerler olarak eklenir. Duş tabanı kalır.
- **Önce yedek:** Villa ve SaveManager değişeceği için yeni tarihli yedek alınır.

## Adımlar

### Faz 1: Eşya seçme sistemi (asıl istek)

- [x] 1. Tarihli yedek: git etiketi, repo bundle ve kayıt verisi zip'i.
- [x] 2. Yer kuralları dosyası `content/furniture_places.json`:
  - türler ve kabul ettikleri model aileleri;
  - villadaki her eşya yerinin türü.
- [x] 3. SaveManager'a `furniture_choices.json` deposu: ev başına, doğrulamalı, `.bak` ve salt-okunur korumalı.
- [x] 4. Villada uygulama:
  - eski parçayı gizle, seçilen modeli yerleştir;
  - süsleri taşı;
  - malzeme seçimlerini uygula.
- [x] 5. Furnish paneli:
  - oda, yer listesi, stil filtresi, model ızgarası;
  - canlı ön izleme;
  - Keep, Undo, Close;
  - "Change materials" düğmesi.
- [x] 6. Model küçük resimleri: her aday model için önceden render edilmiş küçük resim.
- [x] 7. Bahçe ve havuz yerleri: şezlonglar, oturma köşesi kanepesi ve koltukları, ateş masası, balkon.
- [x] 8. Tek tıkla oda stili: "Bu odayı İskandinav yap" gibi; odadaki her yere o stilin parçası önizlenir.
- [x] 9. Testler, oyunda ekran görüntüleri, belgeler (`docs/FURNITURE_SYSTEM.md`), değişiklik günlüğü, commit.

### Faz 2: İzin gerektirmeyen ekstralar (Faz 1 bitip zaman kalırsa)

- [x] Görsel olarak hiç bakılmamış 4 dekor ailesi (saat, masa objesi, kavanoz, kitap desteği) için showroom kontrolü.
- [x] Bekleyen commitleri GitHub'a gönderme (itch.io yok).
- [ ] Furnish açıkken eşyaya bakıp E'ye basınca o yerin seçilmesi. Yapmamaya karar verdim: eşyanın etrafına konacak hedef kutusu, üstündeki kamera, mektup ve anı nesnelerinin önünü kesebilir. Duraklatma menüsünden açmak daha güvenli.
- [x] Işığı koruyan abajur malzemesi, böylece lamba abajurları da değişebilir.

### Faz 3: Görünen karakter (5 Aralık, senin isteğin)

- [x] Tarihli yedek: `backup-2026-12-05-pre-character`.
- [x] İki karakter, Kadın ve Erkek. Evin yumuşak, low-poly havasına uyan sade figürler, kodla kuruldu (`docs/CHARACTER.md`).
- [x] Basit animasyon: yürürken kol ve bacak sallanması; dururken nefes, göz kırpma, hafif baş dönüşü; zıplarken kollar kalkar.
- [x] Ev oluştururken seçim ("Bu evde kim olacaksın?") ve Ayarlar'dan değiştirme.
- [x] Birinci şahısta kendi gövden görünmez ama gölgen yerde görünür. **V** ile omzunun arkasından kendini görürsün.
- [x] Partner için hazırlık: karakterin konumu, yönü ve hızı küçük bir pakete dönüşüp başka bir bilgisayarda yumuşakça oynatılabiliyor. Testte doğrulandı.
- [x] Canlı birliktelik: aynı anda evde olmak, birbirini görmek, değişikliklerin 1–2 saniyede gitmesi (5 Aralık akşam; `docs/LIVE_TOGETHER.md`). Gerçek sunucuda ve bu bilgisayarda iki oyun penceresiyle denendi.
- [ ] Canlı birlikteliği iki farklı bilgisayarda denemek (sen ve Naz).

**Canlı birliktelik mümkün mü? Evet, bence mümkün.**
- **Yol:** Supabase Realtime. Her ev için bir kanal açılır; Godot buna `WebSocketPeer` ile bağlanır.
  - "Presence" kimin evde olduğunu söyler.
  - "Broadcast" saniyede 5-10 kez karakter konumunu taşır.
  - Furnish, Decorate, malzeme, anı ve mektup değişikliklerinde de "şu değişti" mesajı gider; diğer taraf hemen eşitleme yapar.
- **Maliyet:** Ücretsiz Supabase planı iki kişi için fazlasıyla yeter.
- **Zor kısımlar:**
  - Bağlantı kopunca yeniden bağlanma.
  - İkisi aynı anda aynı eşyayı değiştirirse son gelen kazanır.
  - Gerçek iki bilgisayarda deneme yapılmalı.
- **Tahmini iş:** 2-3 gün. Önce Furnish, Decorate ve malzeme seçimlerinin normal eşitlemesi gerekiyor; o, sıradaki 4. madde.

### Faz 3b: Karakterler Blender'da (5 Aralık gece, senin geri bildirimin)

- [x] İki karakter Blender'da modellendi, iskelet ve 6 animasyon eklendi (Idle, Walk, Run ve elde tutma halleri). Kodla kurulan eski karakterler kalktı.
- [x] Animasyon hızı hareket hızına bağlı; gövde gidilen yöne dönüyor.
- [x] Fotoğraf ya da mektup alınca arkadan görünüm kalıyor; karakter onu iki eliyle tutuyor.
- [x] Gölgeler ve dokular uzakta da daha net.
- [x] Yedi yeni karakter, farklı kökenlerden (Amara, Mei, Priya; Kwame, Kenji, Omar, Mateo). Hepsi Blender'da, aynı animasyonlarla.
- [x] Ana menüde "Choose Character": solda kadınlar, sağda erkekler, isimsiz, sadece görünüş.
- [x] Canlı evde partnerin karakteri katı (içinden geçilmiyor); menüdeyse gizlenmiyor, başının üstünde "Paused" yazıyor.

### Faz 4: Home Studio (5 Aralık gece, senin uzun isteğin)

- [x] Tarihli yedek: `backup-2026-12-05-pre-design-studio`.
- [x] Çalışma odasındaki masada bilgisayar; E ile açılıyor.
- [x] Oda kartları (canlı oda resmiyle), odanın gerçek 3B görünümü, duvar kesme, döndürme, yakınlaştırma, kaydırma.
- [x] Fareyle vurgulama ve tıklayınca eşyaya özel panel: modeller, malzemeler; duvar ve zemin kaplamaları.
- [x] Önizleme, Uygula, Vazgeç; kaydedilen her şey yeniden başlatınca da duruyor.
- [x] Tek kişi düzenler: süreli kilit (sunucuda ve bu bilgisayarda), sunucu da yazmayı reddediyor.
- [x] Senkronda "sunucuda onaylanan değişiklik kazanır" kuralı.
- [x] Sunucu kilidi canlı kuruldu; iki test hesabıyla 7 senaryonun hepsi gerçek sunucuda geçti (17/17).
- [ ] İki gerçek bilgisayarda, ikisi de oyundayken deneme (sen ve Naz).
- [x] Bir evde en fazla 5 kişi (sahibi dahil); sunucu 6. kişiyi reddediyor (5 Aralık).
- [x] Orijinal (kodla yapılmış) eşyalara malzeme seçimi: hepsi (137/137).
- [x] Bütün odayı tek stile çevirme (her tıklamada stilin sonraki modeli).
- [x] "Önce / sonra" düğmesi: basılı tutunca kayıtlı hali gösteriyor.
- [x] Değiştirilemeyen sabit şeyler (mutfak tezgâhı, duş) tıklamayı tutuyor.
- [x] Eski Furnish ve Decorate panelleri koddan da kaldırıldı (5 Aralık).
- [x] Neredeyse her şey değiştirilebilir: mutfak tezgâhı, ada, buzdolabı, duş, lavabo, raflar, top, halılar, tavan lambaları, duvar resimleri, TV, bahçe ağaçları, şemsiye, plak dolabı, hoparlör. Blender'da 51 yeni model. Sabit kalanlar: ipler ve ışık zincirleri, fotoğraflar, mektuplar ve panoları, kapılar. Merdivenin malzemeleri (basamak, rıht, halı, çubuklar) Entrance hall içinde değişiyor; ayrı Staircase kartı kalktı (7 Aralık).
- [x] Odadan taşan uzun duvarlar stüdyoda oda sınırında kırpılıyor.
- [x] Studio'da şehir sadece bahçe düzenlenirken görünüyor, odalarda gizli; fare yan panele geçince parlama kalkıyor (7 Aralık).
- [x] Studio'da üst kat odasında alt kat duvarları görünmüyor (7 Aralık).
- [x] İlk gerçek sesler (CC0, OpenGameArt): kapılar, araba kapısı, menü tıkları, bahçede kuşlar (içeride kısık), havuzda su (7 Aralık).
- [x] Komşular: iki blok içinde 8 kişi (5 yürüyor, 3 kapı önünde), yakına gelince durup bakıyor, E ile selamlaşma (8 Aralık).
- [x] Köpek: kulübenin önünde bekliyor, oyuncuyu her yerde takip ediyor, oturuyor, E ile sevilince kuyruk sallıyor, komşulara havlıyor (8 Aralık).
- [x] Çalılarda cırcır böcekleri, sadece yakında duyuluyor (8 Aralık).
- [x] Altı köpek türü (golden, husky, dachshund, dalmaçyalı, corgi, beagle), havlama ve yatma animasyonları; N ile köpeğe isim ve tür seçimi (8 Aralık). Partnerle paylaşımı için sunucu değişikliği gerekiyor.
- [x] Hazır karakterlere oturma (sandalye), yere oturma ve yatma animasyonları eklendi; oyunda henüz kullanılmıyor (8 Aralık).
- [x] Karakter yaratıcı: kadınsı/erkeksi gövde, boy, yapı, ten, 12 yüz kaydırıcısı, göz ve dudak rengi, 9 saç, sakal, gözlük, pantolon/etek ve renkler; hazır karakterlerden başlama, rastgele; partner aynı karakteri görüyor (8 Aralık).
- [x] İnsan animasyonları her gövde tipi için tek dosyada, bütün karakterler (hazır ve yaratılan) aynı seti kullanıyor (8 Aralık).
- [x] E ile köpeği sevme: karakter çömelip okşuyor, köpek ele doğru başını kaldırıyor; partner de görüyor (8 Aralık).
- [x] Köpeğin adı ve türü kulübede seçiliyor (E), kulübenin isim levhasında ad yazıyor; köpekteki N kaldırıldı (8 Aralık).
- [x] Kıyafet sistemi ve çalışan gardıroplar: ceket, bere, şapka, atkı, şort ve elbise eklendi, hepsinin rengi seçiliyor; villadaki gardıroba E ile kıyafet değiştiriliyor, şapka takınca saç içine giriyor; partner de görüyor (8 Aralık).
- [x] Noel Baba: bahçede el sallayan Noel Baba (Ev Stüdyosu'nda hediyeli olanla değiştirilebilir) ve çatıdaki bacaya sıkışmış Noel Baba, sokaktan görünüyor (8 Aralık).
- [x] Köpeği birinci şahısta severken kendi kolun ve elin görünüyor, el köpeğin başını okşuyor; isim verilmemiş köpeğin adı "Doggy" (8 Aralık).
- [x] Gardırop ekranı: E ile karakter gardırobun önüne geliyor, kapaklar açılıyor, içi dolu; sağda 8 kategoride 131 parçalık katalog, parçalar tek başına resimli, tıklayınca deneniyor, çakışanlar "Takes off" diye uyarıyor; karakter döndürülüyor (8 Aralık).
- [x] Kıyafet tarzları: oduncu gömleği, takım elbise ve papyon, gotik korse/choker/platform bot, eşofman, kapüşonlu, zincir, tulum, deri ceket, şişme mont, hırka, kot ceket, fötr, kovboy, balıkçı şapkası, kasket, saç bandı, spor ayakkabı; gardıropta tek tıkla giyilen 18 hazır stil; katalog 236 parça (8 Aralık).
- [x] Karakter yaratıcıda kıyafet sekmesi yok (kıyafet gardıroptan); "Surprise me" yine kıyafeti de rastgele seçiyor. Bahçedeki el sallayan Noel Baba kaldırıldı (bacadaki duruyor). Doğum günü hediyesi mutfak adasına taşındı (8 Aralık).
- [x] Hatalar: köpeğin adı kaydedilince çökme, gardırop açılırken Esc'in duraklatma menüsü açması; köpek artık her an zemine oturuyor, zıplanan noktalardan havaya kalkmıyor (8 Aralık).
- [x] Gerçek adım sesleri (çimde ve zeminde ayrı, sol/sağ), animasyondaki ayak basışıyla aynı anda (8 Aralık).
- [x] Komşular boş durmuyor: çim biçen (makineyi itiyor), çit sulayan, yol süpüren, kapıda telefonla konuşan, kapıda sohbet eden iki komşu; parkta göletin çevresinde yürüyenler, koşan, bankta kitap okuyanlar; bazıları serbest dolaşan köpekleriyle; kimse bizim bahçeye girmiyor (8 Aralık).
- [x] Oturma ve yatma: koltuk, sandalye, tabure, bank, bahçe koltukları (E ile otur), yataklar (E ile uzan), şezlonglar (sırtı kalkık uzanma). Oturma yeri eşyaya ait, konuma değil: eşya değişince ya da yeri değişince oturma yeri onunla gidiyor, yükseklik eşyanın kendi modelinden okunuyor. Hareket tuşu, zıplama ya da E ile kalkılıyor. Parktaki banklarda da oturulabiliyor (8 Aralık).
- [x] Etek ve palto etekleri oturunca bacakların üstüne yatıyor, oturağın içinden geçmiyor; parktaki okuyucular bankın içine gömülmüyor. Komşular artık el sallamıyor (8 Aralık).
- [ ] Yere oturma (SitGround) için yer seçimi (halı, çim).
- [x] Test fotoğrafları ve iki test mektubu silindi, yedek masaüstünde (8 Aralık).
- [x] Merdiven altındaki duvar kaldırıldı; altı açık, eğimli boyalı alt yüzey var. Merdiven boşluğundaki duvar şeridi ve ince aralık kapatıldı (7 Aralık).
- [x] Pergola masası başka bir masayla değişince etrafına sandalyeler geliyor; uzun masa örtüsü sığmazsa sadece örtü kalkıyor, vazo ve mumlar kalıyor (7 Aralık).
- [x] Doğum günü hediyesi mutfaktaki yemek masasının üstünde; masa değişince onunla gidiyor (7 Aralık).
- [x] Memory Shelf'te fotoğrafa tıklayınca büyük açılıyor, T ile düzenleniyor, Esc ya da "Return to Memory Shelf" galeriye dönüyor. Letters'ta sadece "Return to letters" var, Esc de listeye dönüyor (7 Aralık).
- [x] Erkek odasındaki alçak raf ters görünüyordu (kapalı kutu); artık önü açık bölmeli (7 Aralık).

## Sonraki fikirler (şimdi yapılmayacak)

- **Dükkan binaları (senin fikrin):** Mahalledeki bazı binalar dükkan olur; içine girip eşyayı orada görür ve seçersin.
  - **Değerlendirmem:** Satış sürümü için mantıklı ve oyuna "gezme" hissi katar. Duoloft gibi rakiplerde bu yok.
  - **Temeli hazır:** Furnish sisteminin "yer + aday modeller + kayıt" yapısı aynen kullanılır. Dükkan sadece başka bir arayüz olur: rafta duran gerçek modeller ve "Bunu salona koy" düğmesi.
  - **Gerekenler:**
    - binaların içi;
    - her stile bir dükkan, örneğin İskandinav dükkanı;
    - satın alma ya da kilit açma kuralı, örneğin oyun içi para.
  - **Dikkat:** Naz'ın doğum günü sürümünde gerekmez. Doğum gününden sonra satış planıyla birlikte ele alınmalı.
- **İstediğin kadar eşya ekleme, yerini değiştirme, çıkarma (senin fikrin, 7 Aralık):** Bugün her eşyanın sabit bir "yeri" var ve sadece modeli değişiyor. Bu fikirde odaya yeni eşya eklenir, sürüklenip taşınır, döndürülür ve istenirse odadan çıkarılır.
  - **Gerekenler:**
    - kayıtta sabit yer listesi yerine "eklenen eşyalar" listesi (model, konum, yön);
    - stüdyoda sürükleme ve döndürme, duvara ve zemine yapışma;
    - çakışma kontrolü (eşya duvarın ya da başka eşyanın içine girmesin), oyuncunun yolu kapanmasın;
    - arkadaşlarla senkron (ekleme ve silme de sunucu kilidiyle).
  - **Dikkat:** Bu çok daha büyük bir iş. Doğum günü sürümünden sonra ele alınmalı.
- Ses üretimi (ACE-Step ve Stable Audio Open Small); senin kararını bekliyor. Bu bilgisayarın ekran kartı RTX 3050 Ti Laptop, 4 GB: ACE-Step için az, Stable Audio Open Small çalışabilir.
- Telefondan iş bırakma (`docs/INBOX.md`); senin kararını bekliyor.
- Mobil sürüm için performans hafifletme. İlk adım atıldı: `docs/PERFORMANCE.md`.

## İlerleme notları

- **5 Aralık, akşamüstü: Faz 1'in 9 adımının hepsi bitti.**
  - Furnish duraklatma menüsünde.
  - 77 iç mekân ve 7 bahçe yeri var, 712 model resmi üretildi.
  - Testlerin hepsi geçiyor ve oyunda ekran görüntüleriyle kontrol edildi.
  - Ayrıntı: `docs/FURNITURE_SYSTEM.md`.
  - Ekran görüntülerinde bir sorun bulup düzelttim: raflı yüksek masalarda masa lambası ve laptop havada kalıyordu. Artık böyle masalarda gizleniyorlar; perdeler yerinde kalıyor.
- Sırada Faz 2 var.
- **5 Aralık, akşam: Faz 2 bitti.**
  - Saat, masa objesi, kavanoz ve kitap desteği ailelerine Godot'da baktım, sorun görmedim.
  - Commitler GitHub'a gönderildi.
  - Abajurlar artık malzeme panelinde değişebiliyor ve ışık vermeye devam ediyor. Bunu testle doğruladım; karanlık bir deneme sahnesinde de baktım: lacivert, adaçayı ve kiremit renkli abajurlar ışık veriyor.
  - "Bakıp E'ye basma" özelliğini bilerek yapmadım, gerekçesi yukarıda.
- **5 Aralık, akşam: Faz 3 (karakter) bitti.**
  - İki karakter, seçim ekranları ve V görünümü hazır; testler geçiyor ve ekran görüntüleriyle baktım.
  - Sırada performans kontrolü (2) ve Furnish/Decorate/malzeme eşitlemesi (4) var.
- **5 Aralık, akşam: Performans kontrolü (2) bitti.**
  - Çizim çağrılarının çoğu güneşin gölgesinden geliyordu.
  - Gölge iki parçaya indirildi; çok küçük eşyalar artık gölge vermiyor, uzaktaki küçük eşyalar çizilmiyor.
  - Çizim çağrıları %22-63 azaldı ve görüntü aynı kaldı (`docs/PERFORMANCE.md`).
- **5 Aralık, gece: Eşitleme (4) kodu bitti.**
  - Furnish, Decorate ve malzeme seçimleri ortak evde partnere gidiyor; sahte sunucu testiyle doğrulandı.
  - Sunucuya tablo eklendi; iki test hesabıyla canlı deneme geçti (33/33).
- **6 Aralık, gece: 0.2.0 itch.io'da** (arkadaş testi için, Windows ve Mac).
- **7 Aralık: Arkadaş testinden gelen üç hata düzeltildi.**
  - Ev Stüdyosu'nda oda değiştirirken çökme: ortak evde arkadaşın bir şeyi değiştirince silinen parçalar yüzündenmiş. Düzeltildi, testle doğrulandı.
  - Arkadan görünümde zıplayınca kameranın üst kata geçmesi düzeltildi.
  - Dokuz karaktere de gerçek zıplama animasyonu eklendi (fotoğraf taşırken de).
- **7 Aralık: Ev ekleme sırası, sarışın karakterler, stüdyoda orijinaller, kameralar ve bahçe bölgeleri.**
  - Ev eklerken önce "yeni ev / ortak ev / davet kodum var" seçiliyor; karakter seçimi oradan kalktı.
  - Üç sarışın karakter eklendi.
  - Stüdyoda orijinal parçaların gerçek resmi görünüyor; dokuz fotoğraf makinesi değiştirilebiliyor.
  - Bahçede önce bölge seçiliyor (havuz kenarı, pergola, oturma alanı, köpek kulübesi), tıklayınca yakınlaşıyor.
- **7 Aralık: Noel.** Salonda ağaç (4 seçenek) ve hediyeler, ön kapıda çelenk (2 seçenek), ön bahçede kardan adam (3 seçenek); hepsi stüdyodan değişiyor.
- **7 Aralık:** Her odadaki fotoğraf makinesi artık farklı bir model (5 model odalara dağıtıldı).
- **7 Aralık:** Stüdyoda Apply hep görünüyor, tablolar kaydediliyor, seçili eşya parlamıyor; masalar duvara sırtını veriyor, masa üstündekiler yeni masanın üstünde kalıyor; çalışma odasına mektup masası; duvar ve zemin seçeneklerinde desen örneği; Memory Shelf galeri oldu; Letters yalnızca başlıkları gösteriyor.
- **8 Aralık, gece: Karakter yenilemesinin 1. kısmı.**
  - Parmaklı eller geldi; bilek ile avuç arasında boşluk ya da basamak kalmadı.
  - Yüzler yenilendi: göz kapağı, kirpik, iris ışıltısı, kavisli kaş, dudak kavsi. Yanak yuvarlakları kalktı, yerine tene işlenmiş allık geldi.
  - Kumaş kütüphanesi kuruldu: örgü, ribana, polar, pamuk, gabardin, denim, takım kumaşı, yün, deri, naylon ve kadife. Desenler Blender'da kodla üretiliyor; renk değiştirme eskisi gibi çalışıyor.
  - Kapüşonlu üst gerçek kapüşonlu oldu: kapüşon, metal halkalı ipler, kanguru cebi.
  - Karakter yaratıcı ve gardırop ortak bir "butik" görünümüne geçti (UiStyle). Yaratıcıda Görünüm sekmesi eklendi; gardırop kategorileri mağaza adlarıyla (Complete styles, Outerwear, Headwear, Neckwear, Accessories).
  - Önce/sonra görüntüleri: `docs/renders/character_overhaul/`.
- **9 Aralık, gece: Karakter yenilemesinin 2. kısmı: vücut baştan tasarlandı.**
  - Vücut artık tüplerden değil, tek parça tasarlanmış bir formdan oluşuyor: omuz kuşağı, göğüs kafesi, bel, kalça, dirsek, diz ve bilek geçişleri yumuşak.
  - Vücut ayarları eklendi: omuz, göğüs, bel, kalça, kol ve bacak (yapı ayarının yanında). Kıyafetler vücutla birlikte büyüyor; kalın yapıda bile palto ya da kazak içinden vücut görünmüyor.
  - İnce, normal ve kalın yapı iki çerçevede önden, yandan, çaprazdan ve arkadan; yürürken, otururken ve çömelirken kontrol edildi (`docs/renders/character_overhaul/body_*`).
  - Hazır karakterlerin hepsi yeni vücutla yeniden üretildi; testler geçiyor.
- **9 Aralık: Büyük istek listesi.**
  - Oturan ve yatan karakter dik duruyor, sadece başı dönüyor (boyun sınırları içinde); bankta kitap okuyanlar artık bize dönmüyor. Köpek gerçek hızda koşuyor ve kendi başına geziyor, bizi takip etmiyor.
  - Gardırop kadın ve erkek diye ayrıldı; her karakter yalnızca kendi kıyafetlerini ve saçlarını görüyor.
  - Kodla çizilmiş "Original" eşyalar kaldırıldı; her yerde Blender modelleri var.
  - Kız ve erkek çocuk odalarına özel 59 eşya (4 stil) ve çocuk duvar kâğıtları geldi; bunlar o odalarda ilk sırada çıkıyor, "tüm odayı stillendir" yalnızca bunları kullanıyor.
  - Mahalle gerçek bir kasabaya döndü: 13 farklı Blender ev tasarımı, 4 gökdelen, 8 çeşit araba. Arabalar yaklaşık 4 blokluk alanda (yürüme sınırının ötesinde de) dolaşıyor, sağdan gidiyor, rastgele dönüyor, öndeki arabayı ve yoldaki insanı bekliyor, park edip çıkıyor; kaldırımlarda 40 park halinde araba var.
  - Saç kütüphanesi: gerçek tutamlardan saçlar. Kadın: katlı uzun, uzun bob, pixie, uzun bukle, at kuyruğu, topuz. Erkek: kazıma, kısa, undercut, geriye tarama, erkek topuzu, kıvırcık üst. Sakal: kirli sakal, kutu sakal, keçi sakal, bıyık ve favori (kısa ve tam sakala ek olarak).
- **9 Aralık, akşam:** Gardırop kapıları yeniden açılıyor (Blender modellerinin kapı kanatları ayrı üretiliyor ve menteşeden dönüyor). Ebeveyn odasına duvarı dolduran 2,5 m'lik geniş gardıroplar geldi (6 model: aynalı beyaz, meşe, ceviz 5 kapaklı, kulpsuz gri, adaçayı yeşili, füme camlı siyah); o oda sadece bunları gösteriyor.
