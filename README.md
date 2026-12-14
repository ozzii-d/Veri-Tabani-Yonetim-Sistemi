# Veri-Tabani-Yonetim-Sistemi

Siteye erişim sağlamak için adres çubuğuna:
    >http://127.0.0.1:8000
adresini yapıştırın.


## Hata Durumunda:

**1 - Giriş için kullanıcının olduğundan emin olun.**

    Aşağıdaki kodu SSMS'de yeni sorgu açarak çalıştırın.
    
    >USE master;
    >GO
    >CREATE LOGIN kullanici WITH PASSWORD = 'VTYS_Proje123!', CHECK_POLICY = OFF;
    >GO
    >USE HavayoluYolcuYonetimDB;
    >GO
    >CREATE USER kullanici FOR LOGIN kullanici;
    >ALTER ROLE db_owner ADD MEMBER kullanici;
    >GO

**2 - Karma modu kontrol edin.**

    Aşağıdaki kodu SSMS'de yeni sorgu açarak çalıştırın.

    >SELECT SERVERPROPERTY('IsIntegratedSecurityOnly') AS sadece_windows;
    >SELECT name FROM sys.server_principals WHERE name = 'kullanici';

    "sadece_windows = 1" ise karma mod kapalıdır.

    Nesne gezgininde sunucunuza sağ tıklayın, özellikler kısmından güvenliği seçin.
    SQL Server ve Windows Kimlik Doğrulama modunu seçin.
    Server'ı yeniden başlatın.

**3 - Sorunlar devam ediyorsa şifreyi baştan yapılandırın.**

    Yeni bir SQL sorgusu oluşturun ve aşağıdaki kodu çalıştırın.

    >USE master;
    >GO
    >IF SUSER_ID('kullanici') IS NULL
    >    CREATE LOGIN kullanici WITH PASSWORD = 'VTYS_Proje123!', CHECK_POLICY = OFF;
    >ELSE
    >    ALTER LOGIN kullanici WITH PASSWORD = 'VTYS_Proje123!', CHECK_POLICY = OFF;
    >ALTER LOGIN kullanici ENABLE;
    >GO
    >USE HavayoluYolcuYonetimDB;
    >GO
    >IF USER_ID('kullanici') IS NULL
    >    CREATE USER kullanici FOR LOGIN kullanici;
    >ALTER ROLE db_owner ADD MEMBER kullanici;
    >GO

    Çalıştırdıktan sonra tekrar sekmeyi açmayı deneyin.

**4 - SERVER_NAME değişkenini ayarlayın**

    main.py dosyasındaki SERVER_NAME değikenini

    >SERVER_NAME = os.getenv("localhost,1433", r"localhost\SQLEXPRESS")

    olacak şekilde değiştirin.

**4.1 - .env ile ortamı ayalayın**

    SERVER_NAME değişkeni

    >SERVER_NAME = os.getenv("DB_SERVER", "localhost,1433")

    olarak kalsın.

    Yeni bir .env dosyası oluşturun

    >DB_SERVER=localhost\SQLEXPRESS

    Satırını ekleyin. DB_SERVER'ı sisteminiz tarafından kullanılan host'a ayarlayabilirsiniz.
    Yeni bir terminal açıp
    >$env:DB_SERVER
    komutu ile DB_SERVER'ın neye ayarlı olduğunu görebilirsiniz.

    Host isminizin ne olduğunu kontrol etmek için SSMS'te bağlı olduğunuz sunucu adına bakabilirsiniz.