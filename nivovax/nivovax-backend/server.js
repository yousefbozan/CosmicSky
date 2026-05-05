require('dotenv').config();
const express = require('express');
const cors = require('cors');
const axios = require('axios');

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors());
app.use(express.json());

// Health check
app.get('/health', (req, res) => {
  res.json({ status: 'ok', message: 'Nivovax Backend is running' });
});

// Kitap Okuma Endpoint (AI kaldırıldı)
app.get('/api/books/:id/read', async (req, res) => {
  try {
    const { id } = req.params;
    
    // Firestore simülasyonu
    const mockBooks = {
      'book1': {
        id: 'book1',
        title: 'Sefiller',
        author: 'Victor Hugo',
        content: 'Bu kitap Jean Valjean\'ın hikayesini anlatır...'
      },
      'book2': {
        id: 'book2',
        title: 'Simyacı',
        author: 'Paulo Coelho',
        content: 'Santiago, İspanya\'dan Endülüs\'e kadar yolculuk eder...'
      }
    };

    const book = mockBooks[id];
    if (!book) {
      return res.status(404).json({ error: 'Kitap bulunamadı' });
    }

    res.json({
      success: true,
      book: book,
      summary: null // AI özeti kaldırıldı
    });
  } catch (error) {
    console.error('Kitap okuma hatası:', error.message);
    res.status(500).json({ error: 'Kitap okunamadı' });
  }
});

// Start server
app.listen(PORT, '0.0.0.0', () => {
  console.log(`Nivovax Backend running on http://0.0.0.0:${PORT}`);
});

module.exports = app;
