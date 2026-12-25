# RiyGo — अलग-अलग Android ऐप और पोर्टल

RiyGo के Android workflow में नौ अलग application IDs के साथ debug APK बनाए जाते हैं:

| ऐप | Android package ID | पोर्टल |
|---|---|---|
| Customer | `in.riygo.customer` | `/portals/customer/` |
| Shopkeeper | `in.riygo.shopkeeper` | `/portals/shopkeeper/` |
| Delivery | `in.riygo.delivery` | `/portals/delivery/` |
| Admin | `in.riygo.admin` | `/portals/admin/` |
| Super Admin | `in.riygo.superadmin` | `/portals/super-admin/` |
| Accounts | `in.riygo.accounts` | `/portals/accounts/` |
| Support | `in.riygo.support` | `/portals/support/` |
| HR | `in.riygo.hr` | `/portals/hr/` |
| Manager | `in.riygo.manager` | `/portals/manager/` |

## अभी क्या तैयार है

- GitHub Actions प्रत्येक भूमिका के लिए अलग package ID और नाम से Android debug APK बनाता है।
- प्रत्येक पोर्टल URL अपने `riygoApp` role marker के साथ RiyGo वेब ऐप खोलता है।
- Login के बाद Supabase profile की वास्तविक भूमिका जाँची जाती है। URL या APK marker किसी को अधिकार नहीं देता। Admin और Super Admin के role gates अलग हैं; database RLS/backend checks सुरक्षा की असली सीमा हैं।
- Pages deployment से पहले JavaScript syntax checks और release smoke tests चलते हैं। Android APK build में भी smoke tests चलते हैं।
- Build GitHub Actions के उपलब्ध free-tier पर निर्भर है; कोई paid build service या स्वतः paid upgrade चालू नहीं है।

## अभी क्या पूरा नहीं है — स्पष्ट स्थिति

ये नौ अलग Android package builds और नौ role-specific entry URLs हैं; **ये अभी नौ स्वतंत्र, अलग-अलग विकसित web applications नहीं हैं**। सभी पोर्टल फिलहाल साझा RiyGo web app पर जाते हैं। Android APK अभी hosted website को WebView में खोलता है, इसलिए इंटरनेट और GitHub Pages उपलब्ध होना जरूरी है। ये debug/testing APK हैं, Play Store के लिए signed production release नहीं।

सभी विभागों के कुछ workflows मौजूद हैं, लेकिन Accounts settlement/payout, वास्तविक payment gateway, SMS/फोन OTP, push notifications, background GPS tracking, पूर्ण HR/payroll approvals और पूर्ण Manager/HQ नियंत्रण को production-ready नहीं माना जाना चाहिए। वास्तविक दुकानें, उत्पाद, कर्मचारी और rider operations जुड़ने के बाद ही वास्तविक operational verification संभव है।

## लाइव करने से पहले

- असली दुकान/उत्पाद और स्टॉक जोड़ना तथा shop/product approval पूरा करना।
- Payment gateway, SMS/OTP और push provider को credentials और स्पष्ट अनुमति के बाद जोड़ना। तब तक COD ही उपलब्ध है; prepaid सक्रिय नहीं है।
- असली rider/device और delivery क्षेत्रों के साथ delivery workflow जाँचना।
- Android release signing, privacy policy, store listing और production security review पूरा करना।

किसी paid सेवा, upgrade या खर्च को उपयोगकर्ता की स्पष्ट मंजूरी के बिना चालू नहीं किया जाएगा।


## Latest verified build — 26 Dec 2026
- Pages deployment: [run 51853809367](https://github.com/binagurjar58055-prog/Riygo/actions/runs/51853809367) — successful.
- Nine role APK jobs: [run 51853809385](https://github.com/binagurjar58055-prog/Riygo/actions/runs/51853809385) — all successful.
- These are debug APKs packaged as temporary Actions artifacts, not signed Play Store releases. Artifact downloads expire 24–25 Jan 2027.
- The role-specific portal URLs are separate entry points, but all still use the shared RiyGo web application shell and backend. They are not nine independently developed websites.
- Do not treat build success as proof of real-world readiness. No live shops, products, service zones, orders, riders or employee records were present in the verified database on 26 Dec 2026.
