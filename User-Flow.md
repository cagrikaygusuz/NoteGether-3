**Uygulama Kullanıcı Akışları (User Flows)**
============================================

Bu belge, kullanıcıların uygulama içindeki temel görevleri tamamlarken izleyeceği adımları ve sistemin bu adımlara nasıl yanıt vereceğini detaylandırır.

### **Akış 1: Yeni Kullanıcı Kayıt Akışı**

**Amaç:** Kullanıcının uygulamayı ilk kez açıp başarılı bir şekilde hesap oluşturması.

1.  **Uygulama Başlatıldı**
    
*   Sistem, uygulamanın logosunu içeren bir **Açılış (Splash) Ekranı** gösterir.
    
1.  **Karşılama/Giriş Ekranı**
    
*   Kullanıcıya seçenekler sunulur:    
*   E-posta ile Kayıt Ol Düğmesi    
*   Google ile Devam Et Düğmesi    
*   Apple ile Devam Et Düğmesi    
*   "Zaten bir hesabın var mı? **Giriş Yap**" Linki
    

1.  **Kullanıcı E-posta ile Kayıt Ol'u Seçer**

*   **Kayıt Formu Ekranı** gösterilir (Ad, E-posta, Şifre alanları). 
*   Kullanıcı bilgileri girer ve Kayıt Ol düğmesine tıklar.

*   **Başarılıysa:**
    *   Sistem hesabı oluşturur, kullanıcıyı doğrular.
    *   Kullanıcı, **Not Listesi (Ana Ekran)**'a yönlendirilir.

*   **Başarısızsa (Örn: E-posta zaten kayıtlı):**
    *   Formda hata mesajı gösterilir ("Bu e-posta adresi zaten kullanılıyor.").
    
1.  **Kullanıcı Google ile Devam Et'i Seçer**

*   Sistem, cihazın **Google Hesap Seçim Penceresi**'ni açar.  
*   Kullanıcı bir Google hesabı seçer.

*   **Başarılıysa:**
    *   Sistem, Google bilgileriyle yeni bir kullanıcı hesabı oluşturur.
    *   Kullanıcı, **Not Listesi (Ana Ekran)**'a yönlendirilir.
  
*   **Başarısızsa (Örn: Ağ hatası):**   
    *   Giriş ekranında bir hata mesajı gösterilir.
    

### **Akış 2: Mevcut Kullanıcı Giriş Akışı**

**Amaç:** Kayıtlı bir kullanıcının hesabına yeniden erişmesi.

1.  **Karşılama/Giriş Ekranı**'na gelinir.
2.  Kullanıcı "**Giriş Yap**" linkine tıklar.
3.  **Giriş Formu Ekranı** gösterilir (E-posta, Şifre alanları).
4.  Kullanıcı bilgilerini girer ve Giriş Yap düğmesine tıklar.
    
*   **Başarılıysa:**   
    *   Sistem kullanıcıyı doğrular ve token'ı alır.
    *   Kullanıcı, en son haliyle **Not Listesi (Ana Ekran)**'a yönlendirilir.
    
*   **Başarısızsa (Örn: Yanlış şifre):**
    *   Formda hata mesajı gösterilir ("E-posta veya şifre hatalı.").
    

### **Akış 3: Yeni Not Oluşturma ve Düzenleme Akışı**
**Amaç:** Kullanıcının yeni bir not oluşturması ve içeriğini düzenlemesi.

1.  Kullanıcı **Not Listesi (Ana Ekran)**'ndadır.  
2.  Ekranın sağ alt köşesindeki **\+ (Yeni Not) Düğmesi**'ne tıklar.
3.  Uygulama, boş bir **Not Düzenleme Ekranı**'na yönlendirir.
    *   İmleç, başlık alanında yanıp sönmeye başlar.
4.  Kullanıcı notun başlığını ve içeriğini yazar.    
    *   Metin formatlama araçlarını kullanır (Kalın, İtalik vb.).
5.  **Otomatik Kaydetme:** Sistem, kullanıcı yazarken değişiklikleri periyodik olarak arka planda sunucuya kaydeder.
6.  Kullanıcı **< (Geri) Düğmesi**'ne tıklar.
7.  Kullanıcı, yeni oluşturulan notun en üstte göründüğü **Not Listesi (Ana Ekran)**'a döner.
    

### **Akış 4: Not Paylaşma ve Ortak Çalışmaya Başlama Akışı**

**Amaç:** Bir not sahibinin (Paylaşan) bir başkasını (Davetli) nota davet etmesi.

#### **A. Paylaşan Kullanıcının Akışı:**

1.  **Not Düzenleme Ekranı**'nda, paylaşmak istediği not açıktır.   
2.  Ekranın sağ üst köşesindeki **Paylaş İkonu**'na tıklar.    
3.  Bir **Paylaşım Seçenekleri Penceresi** açılır.   
    *   İzin seviyesi seçeneği sunulur: Düzenleyebilir / Görüntüleyebilir.       
    *   Bağlantıyı Kopyala Düğmesi bulunur.
4.  Kullanıcı izin seviyesini seçer ve Bağlantıyı Kopyala'ya tıklar.   
5.  Sistem, not için benzersiz ve güvenli bir davet linkini kullanıcının panosuna kopyalar.
6.  Kullanıcı, bu linki istediği bir uygulama (WhatsApp, E-posta vb.) üzerinden **Davetli**'ye gönderir.
    

#### **B. Davetli Kullanıcının Akışı:**

1.  **Davetli**, kendisine gönderilen linke tıklar.    
2.  **Sistem Kontrolü:** Uygulama yüklü mü?
*   **EVET (Uygulama Yüklü):**
    *   Uygulama açılır (deep linking).       
    *   Kullanıcı giriş yapmamışsa, önce **Giriş/Kayıt Ekranı**'na yönlendirilir.
    *   Giriş yaptıktan sonra, paylaşılan not doğrudan **Not Düzenleme Ekranı**'nda açılır.        
    *   Not, kullanıcının **Not Listesi**'ne de eklenir (belki "Benimle Paylaşılanlar" bölümünde).
    
*   **HAYIR (Uygulama Yüklü Değil):**  
    *   Link, cihazın tarayıcısında bir **Web Açılış Sayfası**'na yönlendirir.
    *   Sayfada şu mesaj yer alır: "Bu notu görüntülemek için uygulamayı indirin."
    *   Kullanıcı Uygulamayı İndir düğmesine tıklar ve **App Store / Google Play Store**'a yönlendirilir.
    *   Uygulamayı indirip açtıktan sonra, **Akış 1**'i takip ederek kayıt olur.
    *   Giriş yaptıktan sonra, davet edildiği not otomatik olarak listesinde belirir.
    

### **Akış 5: Gerçek Zamanlı Ortak Düzenleme Akışı**

**Amaç:** İki veya daha fazla kullanıcının aynı not üzerinde eş zamanlı olarak çalıştığı durumu simüle etmek.

1.  **Kullanıcı A** ve **Kullanıcı B**, aynı paylaşılan notu kendi cihazlarında açar.
2.  Ekranın üst kısmında, o an notta aktif olan tüm kullanıcıların **avatarları/profiL resimleri** görünür.
3.  **Kullanıcı A**, notun birinci paragrafına yazı yazmaya başlar.
    *   **Kullanıcı B'nin Ekranında:**   
        *   **Kullanıcı A**'nın adını taşıyan bir imleç, yazdığı yerde belirir.  
        *   **Kullanıcı A**'nın yazdığı karakterler, anında **Kullanıcı B**'nin ekranında da görünür.  

4.  **Kullanıcı B**, notun üçüncü paragrafına bir yapılacaklar listesi eklemeye başlar. 
*   **Kullanıcı A'nın Ekranında:**
    *   **Kullanıcı B**'nin imleci üçüncü paragrafta belirir.
    *   **Kullanıcı B**'nin eklediği liste elemanları anında görünür.
5.  İki kullanıcı da birbirlerinin değişikliklerini gecikmesiz olarak görür, böylece aynı anda farklı yerlerde çalışabilirler.