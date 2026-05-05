#!/usr/bin/env python3
"""
Kütüphane Oluşturma Scripti
Kategorilere göre kitapları Google Books ve Open Library API'lerinden çeker
ve Firestore'a ekler. Mükerrer kontrolü yapar.
"""

import requests
import firebase_admin
from firebase_admin import credentials, firestore
import time
import json
from typing import List, Dict, Optional

class LibraryBuilder:
    def __init__(self, service_account_path='service-account.json'):
        """Firebase bağlantısını başlat"""
        try:
            cred = credentials.Certificate(service_account_path)
            firebase_admin.initialize_app(cred)
            self.db = firestore.client()
            print("✅ Firebase bağlantısı başarılı (Admin yetkisi)")
        except Exception as e:
            print(f"❌ Firebase bağlantı hatası: {e}")
            print("Lütfen service-account.json dosyasını Firebase Console'dan indirin")
            exit(1)
    
    def get_existing_categories(self) -> List[str]:
        """Firestore'dan mevcut kategorileri çeker"""
        try:
            categories_ref = self.db.collection('categories')
            docs = categories_ref.stream()
            categories = [doc.id for doc in docs]
            return categories
        except Exception as e:
            print(f"⚠️ Kategoriler çekilemedi: {e}")
            return []
    
    def check_duplicate_book(self, title: str) -> bool:
        """Kitap adına göre mükerrer kontrolü yapar"""
        try:
            books_ref = self.db.collection('books')
            query = books_ref.where('title', '==', title).limit(1)
            docs = query.stream()
            return len(list(docs)) > 0
        except Exception as e:
            print(f"  ⚠️ Mükerrer kontrol hatası: {e}")
            return False
    
    def fetch_from_google_books(self, category: str, max_results: int = 30) -> List[Dict]:
        """Google Books API'den kategoriye göre kitapları çeker"""
        try:
            # Kategoriye göre arama
            query = f"subject:{category}"
            url = f"https://www.googleapis.com/books/v1/volumes?q={query}&langRestrict=tr&maxResults={max_results}"
            response = requests.get(url, timeout=10)
            
            if response.status_code == 200:
                data = response.json()
                items = data.get('items', [])
                
                books = []
                for item in items:
                    volume_info = item.get('volumeInfo', {})
                    image_links = volume_info.get('imageLinks', {})
                    
                    book = {
                        'title': volume_info.get('title', ''),
                        'author': ', '.join(volume_info.get('authors', [])),
                        'description': volume_info.get('description', ''),
                        'coverUrl': image_links.get('thumbnail', ''),
                        'category': category,
                        'publishedDate': volume_info.get('publishedDate', ''),
                        'pageCount': volume_info.get('pageCount', 0),
                        'previewLink': volume_info.get('previewLink', ''),
                    }
                    
                    # Gerekli alanların dolu olduğunu kontrol et
                    if book['title'] and book['author']:
                        books.append(book)
                
                print(f"  ✅ Google Books: {len(books)} kitap bulundu")
                return books
            else:
                print(f"  ❌ Google Books API hatası: {response.status_code}")
                return []
        except Exception as e:
            print(f"  ❌ Google Books API isteği hatası: {e}")
            return []
    
    def fetch_from_open_library(self, category: str, max_results: int = 30) -> List[Dict]:
        """Open Library API'den kategoriye göre kitapları çeker"""
        try:
            # Open Library'de subject ile arama
            url = f"https://openlibrary.org/search.json?subject={category}&limit={max_results}&language=tur"
            response = requests.get(url, timeout=10)
            
            if response.status_code == 200:
                data = response.json()
                docs = data.get('docs', [])
                
                books = []
                for doc in docs:
                    # Cover ID'den URL oluştur
                    cover_i = doc.get('cover_i')
                    cover_url = f"https://covers.openlibrary.org/b/id/{cover_i}-M.jpg" if cover_i else ''
                    
                    # Yazarları birleştir
                    authors = doc.get('author_name', [])
                    author = ', '.join(authors) if authors else 'Bilinmeyen Yazar'
                    
                    # Açıklama (first_sentence veya notes)
                    description = doc.get('first_sentence', [])
                    if isinstance(description, list) and description:
                        description = ' '.join(description)
                    else:
                        description = doc.get('notes', '')
                    
                    book = {
                        'title': doc.get('title', ''),
                        'author': author,
                        'description': description,
                        'coverUrl': cover_url,
                        'category': category,
                        'publishedDate': doc.get('first_publish_year', ''),
                        'pageCount': doc.get('number_of_pages_median', 0),
                        'previewLink': '',
                    }
                    
                    # Gerekli alanların dolu olduğunu kontrol et
                    if book['title'] and book['author']:
                        books.append(book)
                
                print(f"  ✅ Open Library: {len(books)} kitap bulundu")
                return books
            else:
                print(f"  ❌ Open Library API hatası: {response.status_code}")
                return []
        except Exception as e:
            print(f"  ❌ Open Library API isteği hatası: {e}")
            return []
    
    def fetch_books_for_category(self, category: str, target_count: int = 30) -> List[Dict]:
        """Bir kategori için kitapları çeker (Google Books + Open Library)"""
        print(f"\n📚 Kategori aranıyor: {category}")
        
        all_books = []
        
        # Önce Google Books API'yi dene
        google_books = self.fetch_from_google_books(category, target_count)
        all_books.extend(google_books)
        
        # Eğer yeterli kitap yoksa Open Library'den tamamla
        if len(all_books) < target_count:
            remaining = target_count - len(all_books)
            open_library_books = self.fetch_from_open_library(category, remaining)
            all_books.extend(open_library_books)
        
        # Mükerrerleri temizle (başlık bazında)
        seen_titles = set()
        unique_books = []
        for book in all_books:
            title_lower = book['title'].lower()
            if title_lower not in seen_titles:
                seen_titles.add(title_lower)
                unique_books.append(book)
        
        print(f"  📊 Toplam benzersiz kitap: {len(unique_books)}")
        return unique_books
    
    def add_book_to_firestore(self, book: Dict) -> bool:
        """Kitabı Firestore'a ekler (mükerrer kontrolü ile)"""
        title = book['title']
        
        # Mükerrer kontrol
        if self.check_duplicate_book(title):
            print(f"  ⏭️ Zaten mevcut: {title}")
            return False
        
        try:
            # Firestore alan isimlerini Türkçe'ye çevir
            firestore_data = {
                'title': book['title'],
                'author': book['author'],
                'description': book['description'],
                'coverUrl': book['coverUrl'],
                'thumbnailUrl': book['coverUrl'],  # Geriye uyumluluk
                'category': book['category'],
                'publishedDate': book['publishedDate'],
                'pageCount': book['pageCount'],
                'previewLink': book['previewLink'],
                'fullContent': book['description'],  # Açıklamayı içerik olarak da kullan
                'pages': [],  # Boş liste
                'createdAt': firestore.SERVER_TIMESTAMP,
            }
            
            self.db.collection('books').add(firestore_data)
            print(f"  ✅ Eklendi: {title}")
            return True
        except Exception as e:
            print(f"  ❌ Firestore eklenirken hata: {e}")
            return False
    
    def build_library(self):
        """Kütüphaneyi oluşturur"""
        print("="*60)
        print("📚 Kütüphane Oluşturma Scripti")
        print("="*60)
        
        # Kategori listesi
        base_categories = [
            'bilim kurgu',
            'dünya klasikleri',
            'kişisel gelişim',
            'teknoloji',
            'roman',
            'tarih',
            'felsefe',
            'psikoloji',
            'ekonomi',
            'sanat',
            'edebiyat',
            'bilim',
            'sağlık',
            'eğitim',
            'çocuk',
            'macera',
            'gerilim',
            'fantastik',
        ]
        
        # Mevcut kategorileri ekle
        existing_categories = self.get_existing_categories()
        if existing_categories:
            print(f"\n📋 Mevcut kategoriler: {existing_categories}")
            base_categories.extend(existing_categories)
        
        # Kategorileri benzersiz yap
        all_categories = list(set(base_categories))
        print(f"\n📋 Toplam kategori: {len(all_categories)}")
        
        total_added = 0
        total_skipped = 0
        total_error = 0
        
        # Her kategori için kitapları çek ve ekle
        for category in all_categories:
            print(f"\n{'='*60}")
            print(f"📖 Kategori: {category}")
            print(f"{'='*60}")
            
            # Kitapları çek
            books = self.fetch_books_for_category(category, target_count=30)
            
            # Firestore'a ekle
            for book in books:
                if self.add_book_to_firestore(book):
                    total_added += 1
                else:
                    total_skipped += 1
                
                # Rate limiting
                time.sleep(0.2)
            
            # Kategori arası bekleme
            time.sleep(1)
        
        print(f"\n{'='*60}")
        print("📊 Özet:")
        print(f"  ✅ Toplam eklenen: {total_added}")
        print(f"  ⏭️ Atlanan (mükerrer): {total_skipped}")
        print(f"  ❌ Hata: {total_error}")
        print(f"{'='*60}")
        print("✅ Kütüphane oluşturma tamamlandı!")

def main():
    """Ana fonksiyon"""
    # Service account dosyası yolu
    service_account_path = input("Service account dosyası yolu (varsayılan: service-account.json): ") or "service-account.json"
    
    # Library builder başlat
    builder = LibraryBuilder(service_account_path)
    
    # Kütüphaneyi oluştur
    builder.build_library()

if __name__ == "__main__":
    main()
