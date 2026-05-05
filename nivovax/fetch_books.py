#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Google Books, Open Library ve Gutenberg API'lerinden Türkçe kitapları çeken script.
Firestore'a kaydeder.
"""

import firebase_admin
from firebase_admin import credentials, firestore
import requests
import sys
import time
import os

# .env dosyasını yükle
try:
    from dotenv import load_dotenv
    load_dotenv()
    DOTENV_AVAILABLE = True
except ImportError:
    DOTENV_AVAILABLE = False

def kontrol_ve_icerik_olustur(description, kitap_adi, yazar, kategori):
    """Description kontrolü yap, içerik yoksa varsayılan metin oluştur"""
    if description and len(description) >= 100:
        return description, False
    
    # Varsayılan şablon
    default_text = f"""{yazar} tarafından kaleme alınan '{kitap_adi}', {kategori} alanında önemli bir eserdir. 

Bu eser, okuyucuyu derin ve sürükleyici bir yolculuğa çıkarırken, türünün en dikkat çeken örneklerinden biri olarak kabul edilir. Kitap, ana temaları, karakter gelişimi ve olay örgüsüyle okuyucuyu etkisi altına alıyor.

Nivovax kütüphanesinin bu değerli parçası, akıcı bir üslupla yazılmış olup, sayfaları çevirirken okuyucuyu bambaşka dünyalara götürüyor. {kategori} meraklıları için mutlaka incelenmesi gereken derinlikli bir içeriğe sahip olan bu eser, kütüphanenizin vazgeçilmez bir parçası olacaktır."""
    
    return default_text, False

def fetch_with_retry(url, max_retries=3, timeout=10):
    """URL'yi çeker, hata durumunda retry yapar"""
    for attempt in range(max_retries):
        try:
            response = requests.get(url, timeout=timeout)
            
            if response.status_code == 200:
                return response
            elif response.status_code == 503:
                print(f"🚨 Sunucu meşgul (503), 5 saniye bekleyip tekrar deniyorum... (Deneme {attempt + 1}/{max_retries})")
                time.sleep(5)
            else:
                print(f"⚠️ HTTP {response.status_code} hatası")
                return None
                
        except requests.exceptions.Timeout:
            print(f"⏱️ Timeout! {timeout} saniye içinde yanıt gelmedi. (Deneme {attempt + 1}/{max_retries})")
        except requests.exceptions.ConnectionError:
            print(f"🌐 İnternet veya DNS sorunu! Bağlantını kontrol et bro. (Deneme {attempt + 1}/{max_retries})")
            time.sleep(2)
        except Exception as e:
            print(f"❌ Beklenmedik hata: {e} (Deneme {attempt + 1}/{max_retries})")
        
        if attempt < max_retries - 1:
            time.sleep(2)
    
    return None

def fetch_books_from_google_books(query, max_results=20, category='diger', language=None):
    """Google Books API'den kitapları çeker"""
    try:
        url = f"https://www.googleapis.com/books/v1/volumes?q={query}&maxResults={max_results}"
        time.sleep(2)
        response = fetch_with_retry(url, max_retries=3, timeout=10)
        
        if response is None:
            return []
        
        data = response.json()
        items = data.get('items', [])
        
        books = []
        for item in items:
            volume_info = item.get('volumeInfo', {})
            detected_language = volume_info.get('language', 'unknown')
            
            book = {
                'id': item.get('id'),
                'title': volume_info.get('title', ''),
                'authors': ', '.join(volume_info.get('authors', ['Bilinmeyen'])),
                'thumbnail': volume_info.get('imageLinks', {}).get('thumbnail', ''),
                'description': volume_info.get('description', ''),
                'pageCount': volume_info.get('pageCount', 0),
                'previewLink': volume_info.get('previewLink', ''),
                'category': category,
                'source': 'Google Books',
                'language': detected_language
            }
            books.append(book)
        
        print(f"✅ Google Books'tan {len(books)} kitap çekildi")
        return books
    except Exception as e:
        print(f"❌ Google Books çekme hatası: {e}")
        return []

def fetch_books_from_open_library(query, max_results=20, category='diger', language=None):
    """Open Library API'den kitapları çeker"""
    try:
        url = f"https://openlibrary.org/search.json?q={query}&limit={max_results}"
        time.sleep(2)
        response = fetch_with_retry(url, max_retries=3, timeout=15)
        
        if response is None:
            return []
        
        data = response.json()
        docs = data.get('docs', [])
        
        books = []
        for doc in docs:
            work_id = doc.get('key', '').replace('/works/', '')
            title = doc.get('title', '')
            authors = ', '.join(doc.get('author_name', ['Bilinmeyen']))
            first_publish_year = str(doc.get('first_publish_year', ''))
            cover_id = doc.get('cover_i')
            
            if not title:
                continue
            
            description = fetch_open_library_description(work_id)
            cover_url = f"https://covers.openlibrary.org/b/id/{cover_id}-M.jpg" if cover_id else ''
            doc_language = doc.get('language', ['unknown'])
            detected_lang = doc_language[0] if isinstance(doc_language, list) and doc_language else (language if language else 'unknown')
            
            book = {
                'id': f"ol_{work_id}",
                'title': title,
                'authors': authors,
                'thumbnail': cover_url,
                'description': description,
                'pageCount': 0,
                'previewLink': f"https://openlibrary.org{doc.get('key', '')}",
                'category': category,
                'source': 'Open Library',
                'language': detected_lang,
                'year': first_publish_year
            }
            books.append(book)
        
        print(f"✅ Open Library'den {len(books)} kitap çekildi")
        return books
    except Exception as e:
        print(f"❌ Open Library çekme hatası: {e}")
        return []

def fetch_open_library_description(work_id):
    """Open Library'den kitap açıklamasını çeker"""
    try:
        url = f"https://openlibrary.org/works/{work_id}.json"
        response = fetch_with_retry(url, max_retries=2, timeout=10)
        
        if response is None:
            return ''
        
        data = response.json()
        description = data.get('description')
        
        if isinstance(description, str):
            return description
        elif isinstance(description, dict):
            return description.get('value', '')
        
        return ''
    except Exception as e:
        print(f"Open Library açıklama çekme hatası: {e}")
        return ''

def fetch_gutenberg_full_text(title):
    """Gutenberg'ten tam metin çeker"""
    try:
        url = f"https://gutendex.com/books?search={title}"
        response = fetch_with_retry(url, max_retries=2, timeout=15)
        
        if response is None:
            return ''
        
        data = response.json()
        results = data.get('results', [])
        
        if results:
            first_book = results[0]
            formats = first_book.get('formats', {})
            text_url = (formats.get('text/plain') or 
                       formats.get('text/html') or 
                       formats.get('text/html; charset=utf-8'))
            
            if text_url:
                text_response = fetch_with_retry(text_url, max_retries=2, timeout=30)
                if text_response:
                    return text_response.text
        return ''
    except Exception as e:
        print(f"Gutenberg metin çekme hatası: {e}")
        return ''

def split_text_to_pages(text, chars_per_page=1000):
    """Metni sayfalara böler"""
    if not text:
        return []
    pages = []
    for i in range(0, len(text), chars_per_page):
        end = min(i + chars_per_page, len(text))
        pages.append(text[i:end])
    return pages

def save_books_to_firestore(books, db):
    """Kitapları Firestore'a kaydeder"""
    added_count = 0
    for book in books:
        try:
            doc_ref = db.collection('books').document(book['id'])
            if doc_ref.get().exists:
                continue
            
            raw_description = book.get('description', '')
            full_content = ''
            
            if book['source'] == 'Google Books' and 'gutenberg' in raw_description.lower():
                full_content = fetch_gutenberg_full_text(book['title'])
                if full_content:
                    raw_description = full_content[:2000]
            
            content, _ = kontrol_ve_icerik_olustur(
                description=raw_description,
                kitap_adi=book['title'],
                yazar=book['authors'],
                kategori=book['category']
            )
            
            pages = split_text_to_pages(full_content) if full_content else []
            
            doc_ref.set({
                'kitapAdi': book['title'],
                'yazar': book['authors'],
                'kapakResmi': book['thumbnail'],
                'icerik': content[:2000],
                'tamIcerik': full_content if full_content else content,
                'kategori': book['category'],
                'sayfaSayisi': len(pages) if pages else 1,
                'sayfalar': pages if pages else [content],
                'onizlemeLinki': book['previewLink'],
                'dil': book['language'],
                'kaynak': book['source'],
                'eklenmeTarihi': firestore.SERVER_TIMESTAMP
            })
            added_count += 1
            print(f"✅ Eklendi: {book['title']}")
            
        except Exception as e:
            print(f"❌ Kitap kaydetme hatası: {e}")
    return added_count

def main():
    """Ana fonksiyon"""
    print("🚀 Kitap Çekme Scripti (AI Kaldırıldı)")
    
    try:
        cred = credentials.Certificate('service-account.json')
        firebase_admin.initialize_app(cred)
        db = firestore.client()
        print("✅ Firebase bağlantısı başarılı\n")
    except Exception as e:
        print(f"❌ Firebase bağlantı hatası: {e}")
        sys.exit(1)
    
    categories = [
        {'query': 'roman novel', 'category': 'Roman'},
        {'query': 'bilim kurgu science fiction', 'category': 'Bilim Kurgu'},
        {'query': 'felsefe philosophy', 'category': 'Felsefe'},
        {'query': 'tarih history', 'category': 'Tarih'},
        {'query': 'yazılım programming software', 'category': 'Yazılım'},
        {'query': 'klasik classic literature', 'category': 'Klasik'},
    ]
    
    total_added = 0
    for cat in categories:
        print(f"\n📖 [{cat['category'].upper()}] aranıyor...")
        google_books = fetch_books_from_google_books(cat['query'], max_results=10, category=cat['category'])
        total_added += save_books_to_firestore(google_books, db)
    
    print(f"\n🎉 TOPLAM {total_added} KİTAP EKLENDİ")

if __name__ == "__main__":
    main()
