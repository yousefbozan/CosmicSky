#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Kutuphane Olusturma Scripti
Kategorilere gore kitaplari Google Books ve Open Library API'lerinden ceker
ve Firestore'a ekler. Mukerrer kontrolu yapar.
"""

import requests
import firebase_admin
from firebase_admin import credentials, firestore
import time
from typing import List, Dict

class LibraryBuilder:
    def __init__(self, service_account_path='service-account.json'):
        """Firebase baglantisini baslat"""
        try:
            cred = credentials.Certificate(service_account_path)
            firebase_admin.initialize_app(cred)
            self.db = firestore.client()
            print("[OK] Firebase baglantisi basarili (Admin yetkisi)")
        except Exception as e:
            print(f"[HATA] Firebase baglanti hatasi: {e}")
            print("Lutfen service-account.json dosyasini Firebase Console'dan indirin")
            exit(1)

    def get_search_term(self, category_id: str) -> str:
        """Flutter kategori ID'sini API search term'ine çevirir"""
        category_map = {
            'roman': 'fiction novel',
            'bilim_kurgu': 'science fiction',
            'felsefe': 'philosophy',
            'tarih': 'history',
            'yazilim': 'programming computer science',
            'psikoloji': 'psychology',
            'mitoloji': 'mythology',
            'polisiye': 'crime mystery detective',
            'ekonomi': 'economics finance',
            'siir': 'poetry',
            'biyografi': 'biography autobiography',
            'sanat': 'art design',
            'saglik': 'health wellness',
            'din': 'religion spirituality',
            'korku': 'horror thriller',
            'cocuk': 'children',
            'mutfak': 'cookbook recipes',
            'macera': 'adventure',
            'egitim': 'education',
            'hukuk': 'law legal',
            'diger': 'general',
        }
        return category_map.get(category_id, category_id)
    
    def check_duplicate_book(self, title: str, new_dil: str) -> bool:
        """Kitap adina gore mukerrer kontrolu yapar, Turkce oncelikli"""
        try:
            books_ref = self.db.collection('books')
            query = books_ref.where('kitapAdi', '==', title).limit(2)
            docs = list(query.stream())

            if not docs:
                return False  # Kitap yok, eklenebilir

            # Mevcut kitap varsa dil kontrolu yap
            for doc in docs:
                existing_dil = doc.get('dil', 'en')
                if existing_dil == 'tr':
                    # Mevcut kitap Turkce, yeni kitap da Turkce ise atla
                    if new_dil == 'tr':
                        return True
                    # Mevcut Turkce, yeni Ingilizce ise Turkceyi koru
                    return True
                elif existing_dil == 'en' and new_dil == 'tr':
                    # Mevcut Ingilizce, yeni Turkce ise Ingilizceyi sil, Turkceyi ekle
                    doc.reference.delete()
                    print(f"  [GUNCELLE] Ingilizce silindi, Turkce eklenecek: {title}")
                    return False

            # Mevcut kitap Ingilizce ve yeni de Ingilizce ise atla
            return True
        except Exception as e:
            print(f"  [UYARI] Mukerrer kontrol hatasi: {e}")
            return False
    
    def fetch_from_google_books(self, category_id: str, max_results: int = 30) -> List[Dict]:
        """Google Books API'den kategoriye göre kitapları çeker"""
        try:
            search_term = self.get_search_term(category_id)
            query = f"subject:{search_term}"
            # langRestrict=tr ile mostly Turkish, ama global kitaplar için İngilizce de gelebilir
            url = f"https://www.googleapis.com/books/v1/volumes?q={query}&langRestrict=tr&maxResults={max_results}"
            response = requests.get(url, timeout=10)

            if response.status_code == 200:
                data = response.json()
                items = data.get('items', [])

                books = []
                for item in items:
                    volume_info = item.get('volumeInfo', {})
                    image_links = volume_info.get('imageLinks', {})

                    # Dil tespiti
                    language = volume_info.get('language', 'en')
                    if language == 'tr':
                        dil = 'tr'
                    elif language == 'en':
                        dil = 'en'
                    else:
                        dil = 'en'  # Diğer diller varsayılan olarak English Books'a

                    # Kategori yönlendirme
                    if dil == 'tr':
                        target_category = category_id
                    else:
                        target_category = 'english_books'  # İngilizce kitaplar bu kategoriye

                    description = volume_info.get('description', '')
                    if not description or description.strip() == '':
                        description = 'Bu kitap için özet bilgi henüz eklenmemiştir.'

                    book = {
                        'title': volume_info.get('title', ''),
                        'author': ', '.join(volume_info.get('authors', [])),
                        'description': description,
                        'coverUrl': image_links.get('thumbnail', ''),
                        'category': target_category,  # Dil bazlı kategori yönlendirme
                        'dil': dil,  # Dil alanı
                        'publishedDate': volume_info.get('publishedDate', ''),
                        'pageCount': volume_info.get('pageCount', 0),
                        'previewLink': volume_info.get('previewLink', ''),
                    }

                    if book['title'] and book['author']:
                        books.append(book)

                print(f"  [OK] Google Books: {len(books)} kitap bulundu (TR: {sum(1 for b in books if b['dil']=='tr')}, EN: {sum(1 for b in books if b['dil']=='en')})")
                return books
            else:
                print(f"  [HATA] Google Books API hatasi: {response.status_code}")
                return []
        except Exception as e:
            print(f"  [HATA] Google Books API istegi hatasi: {e}")
            return []
    
    def fetch_from_open_library(self, category_id: str, max_results: int = 30) -> List[Dict]:
        """Open Library API'den kategoriye göre kitapları çeker"""
        try:
            search_term = self.get_search_term(category_id)
            # language=tur ile mostly Turkish, ama global kitaplar için İngilizce de gelebilir
            url = f"https://openlibrary.org/search.json?subject={search_term}&limit={max_results}&language=tur"
            response = requests.get(url, timeout=10)

            if response.status_code == 200:
                data = response.json()
                docs = data.get('docs', [])

                books = []
                for doc in docs:
                    cover_i = doc.get('cover_i')
                    cover_url = f"https://covers.openlibrary.org/b/id/{cover_i}-M.jpg" if cover_i else ''

                    authors = doc.get('author_name', [])
                    author = ', '.join(authors) if authors else 'Bilinmeyen Yazar'

                    description = doc.get('first_sentence', [])
                    if isinstance(description, list) and description:
                        description = ' '.join(description)
                    else:
                        description = doc.get('notes', '')

                    if not description or description.strip() == '':
                        description = 'Bu kitap için özet bilgi henüz eklenmemiştir.'

                    # Dil tespiti
                    languages = doc.get('language', [])
                    if 'tur' in languages or 'tr' in languages:
                        dil = 'tr'
                    elif 'eng' in languages or 'en' in languages:
                        dil = 'en'
                    else:
                        dil = 'en'  # Diğer diller varsayılan olarak English Books'a

                    # Kategori yönlendirme
                    if dil == 'tr':
                        target_category = category_id
                    else:
                        target_category = 'english_books'  # İngilizce kitaplar bu kategoriye

                    book = {
                        'title': doc.get('title', ''),
                        'author': author,
                        'description': description,
                        'coverUrl': cover_url,
                        'category': target_category,  # Dil bazlı kategori yönlendirme
                        'dil': dil,  # Dil alanı
                        'publishedDate': doc.get('first_publish_year', ''),
                        'pageCount': doc.get('number_of_pages_median', 0),
                        'previewLink': '',
                    }

                    if book['title'] and book['author']:
                        books.append(book)

                print(f"  [OK] Open Library: {len(books)} kitap bulundu (TR: {sum(1 for b in books if b['dil']=='tr')}, EN: {sum(1 for b in books if b['dil']=='en')})")
                return books
            else:
                print(f"  [HATA] Open Library API hatasi: {response.status_code}")
                return []
        except Exception as e:
            print(f"  [HATA] Open Library API istegi hatasi: {e}")
            return []

    def fetch_from_gutenberg(self) -> List[Dict]:
        """Gutendex API'den 100 Türkçe ve 100 İngilizce popüler klasik kitap çeker"""
        try:
            books = []
            max_per_language = 100

            # Türkçe kitapları çek (pagination ile, max 100)
            print("  [INFO] Türkçe kitaplar çekiliyor (max 100)...")
            tr_url = f"https://gutendex.com/books?languages=tr&sort=popular&limit=32"
            retry_count = 0
            tr_count = 0
            while tr_url and tr_count < max_per_language:
                try:
                    tr_response = requests.get(tr_url, timeout=30)
                    if tr_response.status_code == 200:
                        tr_data = tr_response.json()
                        tr_results = tr_data.get('results', [])
                        for result in tr_results:
                            if tr_count >= max_per_language:
                                break
                            book = self._process_gutenberg_book(result, 'tr')
                            if book:
                                books.append(book)
                                tr_count += 1
                        # Sonraki sayfa
                        tr_url = tr_data.get('next')
                        retry_count = 0  # Reset retry count on success
                        if tr_url and tr_count < max_per_language:
                            print(f"    [INFO] Sonraki sayfa yükleniyor... (Toplam TR: {tr_count})")
                            time.sleep(1)
                    else:
                        break
                except Exception as e:
                    retry_count += 1
                    if retry_count < 3:
                        print(f"    [YENIDEN] Türkçe sayfa yeniden deneniyor ({retry_count}/3)...")
                        time.sleep(2)
                        continue
                    else:
                        print(f"    [UYARI] Türkçe sayfa yükleme hatasi: {e}")
                        break

            # İngilizce kitapları çek (pagination ile, max 100)
            print("  [INFO] İngilizce kitaplar çekiliyor (max 100)...")
            en_url = f"https://gutendex.com/books?languages=en&sort=popular&limit=32"
            retry_count = 0
            en_count = 0
            while en_url and en_count < max_per_language:
                try:
                    en_response = requests.get(en_url, timeout=30)
                    if en_response.status_code == 200:
                        en_data = en_response.json()
                        en_results = en_data.get('results', [])
                        for result in en_results:
                            if en_count >= max_per_language:
                                break
                            book = self._process_gutenberg_book(result, 'en')
                            if book:
                                books.append(book)
                                en_count += 1
                        # Sonraki sayfa
                        en_url = en_data.get('next')
                        retry_count = 0  # Reset retry count on success
                        if en_url and en_count < max_per_language:
                            print(f"    [INFO] Sonraki sayfa yükleniyor... (Toplam EN: {en_count})")
                            time.sleep(1)
                    else:
                        break
                except Exception as e:
                    retry_count += 1
                    if retry_count < 3:
                        print(f"    [YENIDEN] İngilizce sayfa yeniden deneniyor ({retry_count}/3)...")
                        time.sleep(2)
                        continue
                    else:
                        print(f"    [UYARI] İngilizce sayfa yükleme hatasi: {e}")
                        break

            print(f"  [OK] Gutenberg: {len(books)} kitap bulundu (TR: {tr_count}, EN: {en_count})")
            return books
        except Exception as e:
            print(f"  [HATA] Gutenberg API istegi hatasi: {e}")
            return []

    def _process_gutenberg_book(self, result: Dict, dil: str) -> Dict:
        """Gutenberg kitabını işler ve tam metni indirir"""
        try:
            title = result.get('title', '')
            authors = result.get('authors', [])
            author = ', '.join([a['name'] for a in authors]) if authors else 'Bilinmeyen Yazar'

            if not title or not author:
                return None

            # text/plain format linkini bul
            formats = result.get('formats', {})
            text_url = formats.get('text/plain') or formats.get('text')

            # Tam metni indir
            full_text = ''
            if text_url:
                try:
                    text_response = requests.get(text_url, timeout=30)
                    if text_response.status_code == 200:
                        full_text = text_response.text
                        # Gutenberg header/footer temizle
                        full_text = self._clean_gutenberg_text(full_text)
                except Exception as e:
                    print(f"    [UYARI] Metin indirme hatasi: {e}")
                    full_text = 'Bu kitap için tam metin indirilemedi.'

            if not full_text or full_text.strip() == '':
                full_text = 'Bu kitap için tam metin bulunamadi.'

            # Kapak resmi - Gutenberg'de yoksa Google Books'tan al
            cover_url = ''
            if result.get('formats', {}).get('image/jpeg'):
                cover_url = result['formats']['image/jpeg']
            else:
                cover_url = self._fetch_cover_from_google_books(title, author)

            book = {
                'title': title,
                'author': author,
                'description': full_text[:500] + '...' if len(full_text) > 500 else full_text,  # Kısa özet
                'fullContent': full_text,  # Tam metin
                'coverUrl': cover_url,
                'category': 'klasik',  # Klasik kategorisi
                'dil': dil,
                'publishedDate': result.get('download_count', 0),  # Download count
                'pageCount': 0,  # Gutenberg'de sayfa sayısı yok
                'previewLink': '',
            }

            return book
        except Exception as e:
            print(f"    [UYARI] Kitap işleme hatasi: {e}")
            return None

    def _clean_gutenberg_text(self, text: str) -> str:
        """Gutenberg header/footer yasal uyarılarını temizler"""
        lines = text.split('\n')
        cleaned_lines = []
        in_content = False
        end_markers = ['*** END OF', '***END OF', 'End of Project Gutenberg']

        for line in lines:
            # Başlangıç işaretlerini atla
            if not in_content:
                if '*** START OF' in line or '***START OF' in line:
                    in_content = True
                    continue
                if line.strip().startswith('Title:') or line.strip().startswith('Author:'):
                    in_content = True
                continue

            # Bitiş işaretlerini kontrol et
            if any(marker in line for marker in end_markers):
                break

            cleaned_lines.append(line)

        cleaned_text = '\n'.join(cleaned_lines)
        return cleaned_text.strip()

    def _fetch_cover_from_google_books(self, title: str, author: str) -> str:
        """Google Books'tan kapak resmi çeker (fallback)"""
        try:
            query = f"{title} {author}".replace(' ', '+')
            url = f"https://www.googleapis.com/books/v1/volumes?q={query}&maxResults=1"
            response = requests.get(url, timeout=10)

            if response.status_code == 200:
                data = response.json()
                items = data.get('items', [])
                if items:
                    volume_info = items[0].get('volumeInfo', {})
                    image_links = volume_info.get('imageLinks', {})
                    return image_links.get('thumbnail', '')
        except Exception as e:
            print(f"    [UYARI] Google Books kapak arama hatasi: {e}")

        return ''
    
    def fetch_books_for_category(self, category_id: str, target_count: int = 30) -> List[Dict]:
        """Bir kategori icin kitaplari ceker (Google Books + Open Library)"""
        print(f"\n[KITAP] Kategori aranıyor: {category_id}")

        all_books = []

        google_books = self.fetch_from_google_books(category_id, target_count)
        all_books.extend(google_books)

        if len(all_books) < target_count:
            remaining = target_count - len(all_books)
            open_library_books = self.fetch_from_open_library(category_id, remaining)
            all_books.extend(open_library_books)

        seen_titles = set()
        unique_books = []
        for book in all_books:
            title_lower = book['title'].lower()
            if title_lower not in seen_titles:
                seen_titles.add(title_lower)
                unique_books.append(book)

        print(f"  [INFO] Toplam benzersiz kitap: {len(unique_books)}")
        return unique_books
    
    def add_book_to_firestore(self, book: Dict) -> bool:
        """Kitabi Firestore'a ekler (mukerrer kontrolu ile)"""
        title = book['title']
        dil = book.get('dil', 'en')

        if self.check_duplicate_book(title, dil):
            print(f"  [ATLA] Zaten mevcut: {title}")
            return False

        try:
            # Gutenberg'den gelen tam metin varsa onu kullan
            full_content = book.get('fullContent', book.get('description', ''))

            firestore_data = {
                'kitapAdi': book['title'],
                'yazar': book['author'],
                'icerik': book['description'],
                'kapakResmi': book['coverUrl'],
                'coverUrl': book['coverUrl'],  # Geriye uyumluluk
                'thumbnailUrl': book['coverUrl'],  # Geriye uyumluluk
                'kategori': book['category'],
                'category': book['category'],  # Geriye uyumluluk
                'dil': dil,  # Dil alanı
                'yayinYili': book['publishedDate'],
                'publishedDate': book['publishedDate'],  # Geriye uyumluluk
                'sayfaSayisi': book['pageCount'],
                'pageCount': book['pageCount'],  # Geriye uyumluluk
                'onizlemeLinki': book['previewLink'],
                'previewLink': book['previewLink'],  # Geriye uyumluluk
                'tamIcerik': full_content,
                'fullContent': full_content,  # Geriye uyumluluk
                'sayfalar': [],
                'pages': [],  # Geriye uyumluluk
                'createdAt': firestore.SERVER_TIMESTAMP,
            }

            self.db.collection('books').add(firestore_data)
            print(f"  [EKLE] Eklendi: {title} ({dil.upper()})")
            return True
        except Exception as e:
            print(f"  [HATA] Firestore eklenirken hata: {e}")
            return False
    
    def build_library(self):
        """Kutuphaneyi olusturur"""
        print("="*60)
        print("Kutuphane Olusturma Scripti")
        print("="*60)

        categories = [
            'roman',
            'bilim_kurgu',
            'felsefe',
            'tarih',
            'yazilim',
            'psikoloji',
            'mitoloji',
            'polisiye',
            'ekonomi',
            'siir',
            'biyografi',
            'sanat',
            'saglik',
            'din',
            'korku',
            'cocuk',
            'mutfak',
            'macera',
            'egitim',
            'hukuk',
            'diger',
            'english_books',  # İngilizce kitaplar için özel kategori
        ]

        print(f"\n[INFO] Toplam kategori: {len(categories)}")

        total_added = 0
        total_skipped = 0

        # Kategorilerden kitap çek
        for category in categories:
            print(f"\n{'='*60}")
            print(f"[KATEGORI] Kategori: {category}")
            print(f"{'='*60}")

            books = self.fetch_books_for_category(category, target_count=30)

            for book in books:
                if self.add_book_to_firestore(book):
                    total_added += 1
                else:
                    total_skipped += 1

                time.sleep(0.2)

            time.sleep(1)

        # Gutenberg klasik kitapları çek
        print(f"\n{'='*60}")
        print(f"[KATEGORI] Kategori: Gutenberg Klasikleri")
        print(f"{'='*60}")

        gutenberg_books = self.fetch_from_gutenberg()
        for book in gutenberg_books:
            if self.add_book_to_firestore(book):
                total_added += 1
            else:
                total_skipped += 1

            time.sleep(0.5)

        print(f"\n{'='*60}")
        print("[OZET] Ozet:")
        print(f"  [OK] Toplam eklenen: {total_added}")
        print(f"  [ATLA] Atlanan (mukerrer): {total_skipped}")
        print(f"{'='*60}")
        print("[OK] Kutuphane olusturma tamamlandi!")

def main():
    """Ana fonksiyon"""
    print("="*60)
    print("Kutuphane Olusturma Scripti")
    print("="*60)

    service_account_path = "service-account.json"

    builder = LibraryBuilder(service_account_path)
    builder.build_library()

if __name__ == "__main__":
    main()
