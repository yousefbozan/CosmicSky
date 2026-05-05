const axios = require('axios');

class OpenRouterService {
  constructor() {
    this.apiKey = process.env.OPENROUTER_API_KEY;
    this.baseUrl = 'https://openrouter.ai/api/v1/chat/completions';
  }

  async analyzeBook(bookName, author) {
    try {
      const prompt = `"$bookName" kitabı, yazarı: $author

Bu kitabı 2026 perspektifiyle 2500 karakterlik detaylı bir analizle anlat.

Şu başlıkları kullan:
📚 **Kitap Hakkında Geniş Bakış**
- Kitabın ana teması nedir?
- Yazarın yazdığı dönem ve kültürel bağlam
- Kitabın tarihsel önemi

🎯 **Ana Mesajlar ve Temalar**
- Kitabın işlediği ana fikirler
- Karakterlerin gelişimi
- Toplumsal eleştiriler

💡 **Okuyucuya Katacağı Değerler**
- Bu kitap sana ne katacak?
- Hangi düşünce yapılarını geliştirir?
- Günlük hayata nasıl yansır?

⚠️ **Spoiler Uyarısı**
Spoiler içermeyen, merak uyandıran kısa bir uyarı.

☕ **Okuma Deneyimi**
Bu kitabı hangi ortamda okumalısın? (mood, zaman, mekan)

Türkçe yaz, akademik ama samimi bir üslup kullan. Emoji kullanabilirsin. Toplamda 2500 karakter olmalı.`;

      const response = await axios.post(
        this.baseUrl,
        {
          model: 'deepseek/deepseek-chat:free',
          messages: [
            {
              role: 'system',
              content: 'Sen Nivovax uygulaması için kitap analizi yapan bir AI asistanısın. 2026 perspektifiyle detaylı ve ilgi çekici analizler üret.'
            },
            {
              role: 'user',
              content: prompt
            }
          ],
          max_tokens: 2000,
          temperature: 0.7
        },
        {
          headers: {
            'Authorization': `Bearer ${this.apiKey}`,
            'Content-Type': 'application/json',
            'HTTP-Referer': 'https://nivovax.com',
            'X-Title': 'Nivovax'
          }
        }
      );

      if (response.data.choices && response.data.choices.length > 0) {
        return response.data.choices[0].message.content;
      }

      throw new Error('No response from OpenRouter');
    } catch (error) {
      console.error('OpenRouter API Error:', error.response?.data || error.message);
      
      // Fallback to alternative model
      if (error.response?.status === 429 || error.response?.status === 402) {
        return await this.analyzeBookWithMistral(bookName, author);
      }
      
      throw error;
    }
  }

  async analyzeBookWithMistral(bookName, author) {
    try {
      const prompt = `"$bookName" kitabı, yazarı: $author

Bu kitabı 2026 perspektifiyle 2500 karakterlik detaylı bir analizle anlat. Türkçe yaz.`;

      const response = await axios.post(
        this.baseUrl,
        {
          model: 'mistralai/mistral-7b-instruct:free',
          messages: [
            {
              role: 'system',
              content: 'Sen Nivovax uygulaması için kitap analizi yapan bir AI asistanısın.'
            },
            {
              role: 'user',
              content: prompt
            }
          ],
          max_tokens: 2000,
          temperature: 0.7
        },
        {
          headers: {
            'Authorization': `Bearer ${this.apiKey}`,
            'Content-Type': 'application/json',
            'HTTP-Referer': 'https://nivovax.com',
            'X-Title': 'Nivovax'
          }
        }
      );

      if (response.data.choices && response.data.choices.length > 0) {
        return response.data.choices[0].message.content;
      }

      throw new Error('No response from Mistral');
    } catch (error) {
      console.error('Mistral API Error:', error.response?.data || error.message);
      throw error;
    }
  }
}

module.exports = new OpenRouterService();
