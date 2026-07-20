# 3x-ui + Reverse Proxy on Railway

این پروژه، 3x-ui را به همراه یک لایه معکوس (reverse proxy) اجرا می‌کند که پنل مدیریت و اتصالات WebSocket را از طریق **یک دروازه واحد** (پورتی که Railway تخصیص می‌دهد) در دسترس قرار می‌دهد.

## چرا این راه‌حل؟

به‌طور پیش‌فرض، هر بخش 3x-ui روی پورت مجزایی کار می‌کند. از آنجا که Railway فقط به یک پورت دسترسی مستقیم دارد، این پروژه با افزودن یک دروازه nginx، تمام ترافیک را مدیریت می‌کند.

## استقرار

### مرحله ۱: آماده‌سازی ریپازیتوری
یک ریپازیتوری جدید بسازید و فایل‌های زیر را در ریشه قرار دهید:
- `Dockerfile`
- `gateway.conf.template`
- `entrypoint.sh`

### مرحله ۲: اتصال به Railway
1. **New Project → Deploy from GitHub repo** و این ریپازیتوری را انتخاب کنید
2. فرآیند ساخت تصویر کانتینر به‌صورت خودکار انجام می‌شود
3. پس از اتمام، به **Settings → Networking** بروید و **Generate Domain** را بزنید

### مرحله ۳: ورود به پنل
آدرس مدیریت:
```
https://your-domain.up.railway.app/managepanel/
```
ورود اولیه با نام کاربری و رمز پیش‌فرض `admin/admin` — حتماً پس از ورود آن را تغییر دهید.

### مرحله ۴: ایجاد اتصال
در پنل، یک اتصال جدید بسازید با مشخصات:

| فیلد | مقدار |
|---|---|
| Protocol | VLESS |
| Listen Port | **8080** |
| Listen IP | خالی یا `0.0.0.0` |
| Network | ws |
| Security | none |
| Path | مسیر دلخواه، مثلاً `/cdn` |

⚠️ توجه: اگر پورت را تغییر دهید، باید مقدار `127.0.0.1:8080` در فایل `gateway.conf.template` را نیز به‌روز کنید.

### مرحله ۵: ساخت لینک اتصال
```
vless://UUID@your-domain.up.railway.app:443?encryption=none&security=tls&sni=your-domain.up.railway.app&fp=chrome&type=ws&host=your-domain.up.railway.app&path=%2Fcdn#MyConfig
```
مقادیر `UUID`، `your-domain` و `path` را با اطلاعات خودتان جایگزین کنید.

## بررسی سریع
در مرورگر باز کنید:
```
https://your-domain.up.railway.app/cdn
```
پیام **"Bad Request"** نشان‌دهنده رسیدن درخواست به Xray است.

## نکات فنی
- تمام اتصالات باید روی پورت داخلی **8080** باشند
- اطلاعات پنل در مسیر `/etc/x-ui` ذخیره می‌شود — برای حفظ تنظیمات در Redeploy از Volume استفاده کنید
