const { onCall, HttpsError } = require("firebase-functions/v2/https");
const { getFirestore } = require("firebase-admin/firestore");
const { initializeApp } = require("firebase-admin/app");
const { VertexAI } = require("@google-cloud/vertexai");

initializeApp();

const project = "nivovax"; 
const location = "us-central1";

exports.getAiRecommendations = onCall({ region: location }, async (request) => {
  // 1. Güvenlik Kontrolü (Firebase Auth UID aktarımı otomatik yapılır)
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Kullanıcı girişi yapılmamış!");
  }

  const uid = request.auth.uid;
  const db = getFirestore();

  try {
    // 2. Kullanıcının son okuduğu 5 kitabı getir
    const historySnap = await db.collection("users").doc(uid)
      .collection("read_history")
      .orderBy("eklenmeTarihi", "desc")
      .limit(5).get();

    if (historySnap.empty) {
        return {
            success: true,
            recommendations: "Henüz hiç kitap okumamışsın. Senin için yeni dünyalar keşfetmeye ne dersin? 📚"
        };
    }

    const history = historySnap.docs.map(doc => doc.data().kitapAdi || doc.data().title).join(", ");

    // 3. Vertex AI Hazırlığı
    const vertexAI = new VertexAI({ project, location });
    const generativeModel = vertexAI.getGenerativeModel({
      model: "gemini-1.5-flash",
    });

    const prompt = `Sen bir kitap asistanısın. Kullanıcının son okuduğu kitaplar: ${history}. 
    Bu zevke uygun, kütüphanemizde bulunabilecek 3 kitap önerisi yap. 
    Kısa ve öz olsun. Türkçe yaz. Samimi bir dil kullan.`;

    const result = await generativeModel.generateContent(prompt);
    const response = await result.response;
    
    return {
      success: true,
      recommendations: response.candidates[0].content.parts[0].text
    };

  } catch (error) {
    console.error("Vertex AI Hatası:", error);
    throw new HttpsError("internal", "AI önerisi oluşturulamadı: " + error.message);
  }
});
