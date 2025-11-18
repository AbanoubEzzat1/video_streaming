const { google } = require('googleapis');
const path = require('path');
const fs = require('fs');

async function getAccessToken() {
  const keyPath = path.join(__dirname, 'serviceAccountKey.json');

  if (!fs.existsSync(keyPath)) {
    console.error("❌ خطأ: ملف serviceAccountKey.json مش موجود في المسار:", keyPath);
    process.exit(1);
  }

  try {
    const auth = new google.auth.GoogleAuth({
      keyFile: keyPath,
      scopes: ['https://www.googleapis.com/auth/firebase.messaging'],
    });

    const client = await auth.getClient(); // بدل getAccessToken مباشرة
    const accessTokenResponse = await client.getAccessToken();

    console.log("✅ Bearer Token:", accessTokenResponse?.token || "undefined");
  } catch (err) {
    console.error("❌ حصل خطأ أثناء الحصول على التوكن:", err);
  }
}

getAccessToken();
