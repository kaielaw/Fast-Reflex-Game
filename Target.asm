org 100h ; Menentukan alamat awal program

section .data
    ; msg_start: Pesan instruksi awal
    msg_start   db "=== FAST REFLEX GAME ===", 0Dh, 0Ah
                db "TEKAN SPASI SAAT 'O' DI DALAM | |", 0Dh, 0Ah, "$"
    
    ; Pesan jika berhasil (HIT)
    msg_hit     db 0Dh, 0Ah, "HIT! GELO JAGO BINGITZ REFLEX DEWA! $"
    
    ; Pesan jika gagal (MISS)
    msg_miss    db 0Dh, 0Ah, "AIH PAYAH! $"
    
    ; target_line: Visualisasi area bidik di baris game
    target_line db "          | |          ", "$" 
    
    ; pos_x: Variabel 1-byte untuk menyimpan koordinat kolom si 'O' (0-22)
    pos_x       db 0        

section .text
start:
    ; 1. Cetak Instruksi Awal
    mov dx, msg_start
    mov ah, 09h
    int 21h

    ; 2. Mengatur Posisi Kursor untuk mencetak background garis target
    mov ah, 02h     ; Set Cursor Position
    mov bh, 0
    mov dh, 5       ; Tentukan baris ke-5 dari atas
    mov dl, 0       ; Tentukan kolom ke-0 (paling kiri)
    int 10h
    
    ; Cetak isi target_line ("          | |          ")
    mov dx, target_line
    mov ah, 09h
    int 21h

game_loop:
    ; 3. Pindahkan kursor ke baris 5, kolom sesuai nilai pos_x saat ini
    mov ah, 02h
    mov bh, 0
    mov dh, 5       
    mov dl, [pos_x] 
    int 10h

    ; Cetak karakter 'O' (Target yang bergerak)
    mov dl, 'O'
    mov ah, 02h     ; Mencetak karakter 'O'
    int 21h

    ; 4. Cek apakah ada tombol keyboard yang ditekan (Non-blocking)
    mov ah, 01h     ; Mengecek apakah ada tombol yang ditekan atau tidak
    int 16h         
    jnz cek_tombol  ; Jika ada tombol ditekan (Zero Flag = 0), lompat ke label cek_tombol

    ; 5. Bagian Delay: Membuat gerakan 'O' sedikit melambat
    mov cx, 01FFh   ; Counter loop luar
delay_luar:
    push cx         ; Simpan nilai CX agar tidak rusak oleh loop dalam
    mov cx, 01FFh   ; Counter loop dalam
delay_dalam:
    loop delay_dalam ; Kurangi CX sampai 0
    pop cx          ; Ambil kembali nilai CX untuk loop luar
    loop delay_luar

    ; 6. Proses Penghapusan Jejak 'O' & Pemulihan Garis
    mov ah, 02h
    mov dl, [pos_x] ; Kembali ke posisi 'O' tadi
    int 10h

    ; Cek apakah posisi sekarang adalah kolom 10 atau 12?
    cmp byte [pos_x], 10    ; Cek kolom 10
    je pulihkan_garis
    cmp byte [pos_x], 12    ; Cek kolom 12
    je pulihkan_garis

    ; Jika bukan 10 atau 12, hapus dengan spasi
    mov dl, ' '             
    jmp hapus_sekarang

pulihkan_garis:
    ; Jika posisi 10 atau 12, gambar ulang garis '|'
    mov dl, '|'             

hapus_sekarang:
    mov ah, 02h
    int 21h         ; Cetak spasi atau garis pembatas

    ; 7. Update Posisi: Gerakkan 'O' ke kanan
    inc byte [pos_x]        ; Tambah nilai kolom (pos_x + 1)
    cmp byte [pos_x], 22    ; Jika sudah mencapai kolom 22 (batas)
    jne lanjut              ; Jika belum, lanjut loop
    mov byte [pos_x], 0     ; Jika sudah mentok, balik lagi ke kolom 0

lanjut:
    jmp game_loop           ; Ulangi proses gambar 'O' di posisi baru

cek_tombol:
    ; Mengambil data tombol yang ditekan oleh user atau pemain
    mov ah, 00h     
    int 16h
    cmp al, ' '     ; Bandingkan tombol yang ditekan dengan kode ASCII Spasi
    jne game_loop   ; Jika yang ditekan bukan spasi, abaikan dan lanjut bergerak

    ; 8. Logika Penentuan HIT/MISS (Batas Kolom 10-12)
    cmp byte [pos_x], 10    ; Cek apakah kolom < 10
    jb meleset              ; Jump if Below (Kalah)
    
    cmp byte [pos_x], 12    ; Cek apakah kolom > 12
    ja meleset              ; Jump if Above (Kalah)

    ; Jika pos_x berada di 10, 11, atau 12, maka menang (HIT!)
    mov dx, msg_hit
    jmp selesai

meleset:
    ; Jika di luar jangkauan target
    mov dx, msg_miss

selesai:
    ; Tampilkan pesan hasil akhir (HIT/MISS)
    mov ah, 09h
    int 21h
    
    ; Keluar program
    mov ah, 4Ch
    int 21h