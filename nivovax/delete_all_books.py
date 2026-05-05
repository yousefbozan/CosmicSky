#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Firestore'daki tüm kitapları siler
"""

import firebase_admin
from firebase_admin import credentials, firestore

def delete_all_books():
    """Firestore'daki tüm kitapları siler"""
    try:
        cred = credentials.Certificate('service-account.json')
        firebase_admin.initialize_app(cred)
        db = firestore.client()
        print("[OK] Firebase baglantisi basarili")
    except Exception as e:
        print(f"[HATA] Firebase baglanti hatasi: {e}")
        return

    try:
        books_ref = db.collection('books')
        docs = books_ref.stream()

        count = 0
        batch = db.batch()
        batch_size = 0

        for doc in docs:
            batch.delete(doc.reference)
            batch_size += 1
            count += 1

            # Her 500 islemden bir batch'i commit et
            if batch_size >= 500:
                batch.commit()
                print(f"  [SIL] {count} kitap silindi...")
                batch = db.batch()
                batch_size = 0

        # Kalan islemleri commit et
        if batch_size > 0:
            batch.commit()

        print(f"\n[OK] Toplam {count} kitap silindi!")

    except Exception as e:
        print(f"[HATA] Silme hatasi: {e}")

if __name__ == '__main__':
    print("="*60)
    print("Firestore Kitap Silme Scripti")
    print("="*60)
    print("[UYARI] Bu islem tum kitaplari silecek!")
    confirmation = input("Devam etmek istiyor musunuz? (E/H): ")

    if confirmation.lower() in ['e', 'evet', 'y', 'yes']:
        delete_all_books()
    else:
        print("Iptal edildi.")
