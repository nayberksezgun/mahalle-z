"""Bütün eşya ikonlarını üretir: python3 uret.py [çıktı klasörü]"""
import sys, ikon_lib as L, yiyecek, malzeme, cihaz, silah, giysi, yapi, ek, silah2
o = sys.argv[1] if len(sys.argv) > 1 else '../../varliklar/esya'; L.uret(list(L.IK), o); print(len(L.IK), 'ikon')
