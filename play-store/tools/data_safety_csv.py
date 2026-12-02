#!/usr/bin/env python3
"""Isi CSV Data safety Play Console dari template hasil export/sample.

Pakai:  python3 data_safety_csv.py template.csv output.csv
Template: Play Console > App content > Data safety > Manage > Export to CSV (atau "Download sample CSV").
Ubah bagian CONFIG di bawah sesuai aplikasi. ID dibaca dari template, tidak ditebak.
"""
import csv, sys

# ---------------- CONFIG ----------------
# Bangkit: data hanya terkirim bila pengguna memilih masuk dengan Google (opsional) atau mengirim
# laporan kesalahan hadist (anonim, opsional). Tanpa akun, tidak ada data yang meninggalkan ponsel.
# ID di bawah DIPERIKA terhadap template; bila ada yang tak ditemukan skrip berhenti dan menyebutnya.
SELECTED = {          # tipe data yang DIKUMPULKAN
    'PSL_NAME',                 # nama akun Google + nama panggilan
    'PSL_EMAIL',                # email akun Google (Firebase Auth)
    'PSL_USER_ACCOUNT',         # UID Firebase
    'PSL_APP_INTERACTIONS',     # hari berturut-turut, angka terbaik, tanggal terakhir, pengaturan pengingat
    'PSL_OTHER_USER_GENERATED_CONTENT',  # keterangan laporan kesalahan hadist
}
OPTIONAL = set(SELECTED)   # semuanya opsional: aplikasi jalan penuh tanpa akun
ACCOUNT_MGMT = {'PSL_NAME', 'PSL_EMAIL', 'PSL_USER_ACCOUNT'}   # tujuan tambahan: Account management
ENCRYPTED_IN_TRANSIT = True
EPHEMERAL = False
SHARED = set()        # Firebase memproses atas nama kami = collected, bukan shared
CREATES_ACCOUNT_IN_APP = True                                  # akun dibuat dari dalam aplikasi (Google)
ACCOUNT_METHODS = {'PSL_ACM_OAUTH'}                            # metode pembuatan akun (cek ID di template)
LOGIN_FROM_OUTSIDE = None
DELETION_URL = 'https://GANTI-DENGAN-URL-KEBIJAKAN-PRIVASI/#hapus-data'   # WAJIB; skrip menolak bila masih GANTI
# ----------------------------------------

def main(src, dst):
    rows = list(csv.reader(open(src, newline='')))
    hdr, body = rows[0], rows[1:]
    if 'GANTI' in DELETION_URL:
        sys.exit('Isi DELETION_URL dengan URL kebijakan privasi yang sudah publik.')
    known = {r[1] for r in body} | {r[0] for r in body}
    missing = sorted(i for i in SELECTED | set(ACCOUNT_METHODS) if i not in known)
    if missing:
        sys.exit('ID tidak ada di template (periksa kolom Response ID): ' + ', '.join(missing))
    top = {('PSL_DATA_COLLECTION_COLLECTS_PERSONAL_DATA', ''): True,
           ('PSL_DATA_COLLECTION_ENCRYPTED_IN_TRANSIT', ''): ENCRYPTED_IN_TRANSIT,
           ('PSL_SUPPORT_DATA_DELETION_BY_USER', 'DATA_DELETION_YES'): True}
    if CREATES_ACCOUNT_IN_APP:
        for m in ACCOUNT_METHODS:
            top[('PSL_SUPPORTED_ACCOUNT_CREATION_METHODS', m)] = True
    else:
        top[('PSL_SUPPORTED_ACCOUNT_CREATION_METHODS', 'PSL_ACM_NONE')] = True
    if LOGIN_FROM_OUTSIDE:
        top[('PSL_HAS_OUTSIDE_APP_ACCOUNTS', '')] = True
        top[('PSL_OUTSIDE_APP_ACCOUNT_TYPES', LOGIN_FROM_OUTSIDE)] = True
    for r in body:
        q, resp, v = r[0], r[1], ''
        if (q, resp) in top:
            v = 'true' if top[(q, resp)] else 'false'
        elif q == 'PSL_DATA_DELETION_URL':
            v = DELETION_URL
        elif q.startswith('PSL_DATA_TYPES_'):
            v = 'true' if resp in SELECTED else ''
        elif q.startswith('PSL_DATA_USAGE_RESPONSES:'):
            _, t, kind = q.split(':')
            if t in SELECTED:
                if kind == 'PSL_DATA_USAGE_COLLECTION_AND_SHARING':
                    v = 'true' if (resp == 'PSL_DATA_USAGE_ONLY_SHARED') == (t in SHARED) and \
                        (resp == 'PSL_DATA_USAGE_ONLY_COLLECTED' or t in SHARED) else ''
                elif kind == 'PSL_DATA_USAGE_EPHEMERAL':
                    v = 'true' if EPHEMERAL else 'false'
                elif kind == 'DATA_USAGE_USER_CONTROL':
                    want = 'PSL_DATA_USAGE_USER_CONTROL_OPTIONAL' if t in OPTIONAL else 'PSL_DATA_USAGE_USER_CONTROL_REQUIRED'
                    v = 'true' if resp == want else ''
                elif kind == 'DATA_USAGE_COLLECTION_PURPOSE':
                    v = 'true' if resp == 'PSL_APP_FUNCTIONALITY' or (resp == 'PSL_ACCOUNT_MANAGEMENT' and t in ACCOUNT_MGMT) else ''
        r[2] = v
    with open(dst, 'w', newline='') as f:
        w = csv.writer(f, lineterminator='\n'); w.writerow(hdr); w.writerows(body)

if __name__ == '__main__':
    main(*sys.argv[1:3])
