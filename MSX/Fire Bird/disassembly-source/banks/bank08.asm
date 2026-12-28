; =============================================================================================
; 불새 봉황편 (火の鳥 鳳凰編, Konami RC747, MSX2) - 뱅크 8
; ROM 파일 10000h-11FFFh, 실행 창 8000h-9FFFh
; 데이터: 스프라이트 그림(뱅크 7에서 이어짐), 보스 그림, 타일 그림.
;
; 줄 끝 주석: CPU 주소, 설명. RAM 이름은 ram.inc, BIOS·매퍼 이름은 msx.inc에 있다.
; "(추정)"은 코드만으로 확정하지 못한 해석, "(용도 미확인)"은 쓰임을 찾지 못한 것이다.
; =============================================================================================

        include "msx.inc"
        include "ram.inc"

        org  8000h

; ---- 앞 뱅크에서 이어지는 부분   8000h-80F7h  (파일 10000h, 248바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 가리키는 코드·표를 찾지 못했다. 앞뒤 그림과 빈틈없이 이어져 풀리므로 쓰이지 않은 그림으로 본다(추정).
        incbin "../data/bank08/b08_8000_sprite_rle_unreferenced.bin"    ; 8000

; ---- sprite_b08_80F8   80F8h-81E2h  (파일 100F8h, 235바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 가리키는 코드·표를 찾지 못했다. 앞뒤 그림과 빈틈없이 이어져 풀리므로 쓰이지 않은 그림으로 본다(추정).
sprite_b08_80F8:
        incbin "../data/bank08/b08_80F8_sprite_rle_unreferenced.bin"    ; 80F8

; ---- sprite_b08_81E3   81E3h-824Dh  (파일 101E3h, 107바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 가리키는 코드·표를 찾지 못했다. 앞뒤 그림과 빈틈없이 이어져 풀리므로 쓰이지 않은 그림으로 본다(추정).
sprite_b08_81E3:
        incbin "../data/bank08/b08_81E3_sprite_rle_unreferenced.bin"    ; 81E3

; ---- sprite_b08_824E   824Eh-82B2h  (파일 1024Eh, 101바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 가리키는 코드·표를 찾지 못했다. 앞뒤 그림과 빈틈없이 이어져 풀리므로 쓰이지 않은 그림으로 본다(추정).
sprite_b08_824E:
        incbin "../data/bank08/b08_824E_sprite_rle_unreferenced.bin"    ; 824E

; ---- sprite_b08_82B3   82B3h-85B2h  (파일 102B3h, 768바이트)
; 스프라이트 그림, 비압축 16x16 패턴.
; 가리키는 코드·표를 찾지 못했다. 앞뒤 그림과 빈틈없이 이어져 풀리므로 쓰이지 않은 그림으로 본다(추정).
sprite_b08_82B3:
        incbin "../data/bank08/b08_82B3_sprite_raw_unreferenced.bin"    ; 82B3

; ---- sprite_b08_85B3   85B3h-886Ch  (파일 105B3h, 698바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 1Bh(스테이지 1 보스).
sprite_b08_85B3:
        incbin "../data/bank08/b08_85B3_sprite_rle.bin"     ; 85B3

; ---- sprite_b08_886D   886Dh-8C18h  (파일 1086Dh, 940바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 1Dh(스테이지 2 보스).
sprite_b08_886D:
        incbin "../data/bank08/b08_886D_sprite_rle.bin"     ; 886D

; ---- sprite_b08_8C19   8C19h-8DDFh  (파일 10C19h, 455바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 1Ch(스테이지 3 보스).
sprite_b08_8C19:
        incbin "../data/bank08/b08_8C19_sprite_rle.bin"     ; 8C19

; ---- sprite_b08_8DE0   8DE0h-90A1h  (파일 10DE0h, 706바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 1Fh(스테이지 5 보스).
sprite_b08_8DE0:
        incbin "../data/bank08/b08_8DE0_sprite_rle.bin"     ; 8DE0

; ---- sprite_b08_90A2   90A2h-9397h  (파일 110A2h, 758바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 20h(스테이지 6 보스).
sprite_b08_90A2:
        incbin "../data/bank08/b08_90A2_sprite_rle.bin"     ; 90A2

; ---- sprite_b08_9398   9398h-93E6h  (파일 11398h, 79바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 24h(불기둥).
sprite_b08_9398:
        incbin "../data/bank08/b08_9398_sprite_rle.bin"     ; 9398

; ---- sprite_b08_93E7   93E7h-9428h  (파일 113E7h, 66바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 23h(폭탄).
sprite_b08_93E7:
        incbin "../data/bank08/b08_93E7_sprite_rle.bin"     ; 93E7

; ---- sprite_b08_9429   9429h-9466h  (파일 11429h, 62바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 22h(단검).
sprite_b08_9429:
        incbin "../data/bank08/b08_9429_sprite_rle.bin"     ; 9429

; ---- sprite_b08_9467   9467h-94A3h  (파일 11467h, 61바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 29h(붉은 소용돌이).
sprite_b08_9467:
        incbin "../data/bank08/b08_9467_sprite_rle.bin"     ; 9467

; ---- sprite_b08_94A4   94A4h-94E5h  (파일 114A4h, 66바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 25h(푸른 가시).
sprite_b08_94A4:
        incbin "../data/bank08/b08_94A4_sprite_rle.bin"     ; 94A4

; ---- sprite_b08_94E6   94E6h-9527h  (파일 114E6h, 66바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 26h(회색 갈고리).
sprite_b08_94E6:
        incbin "../data/bank08/b08_94E6_sprite_rle.bin"     ; 94E6

; ---- sprite_b08_9528   9528h-9568h  (파일 11528h, 65바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 27h(푸른 수리검), 객체 A 28h(푸른 수리검).
sprite_b08_9528:
        incbin "../data/bank08/b08_9528_sprite_rle.bin"     ; 9528

; ---- sprite_b08_9569   9569h-95CFh  (파일 11569h, 103바이트)
; 스프라이트 그림, RLE 압축(rle_unpack_to_vram).
; 쓰는 객체: 객체 A 21h(불꽃).
sprite_b08_9569:
        incbin "../data/bank08/b08_9569_sprite_rle.bin"     ; 9569

; ---- tiles_b08_95D0   95D0h-98CFh  (파일 115D0h, 768바이트)
; 8x8 타일 그림, 2bpp, 48개.
; 쓰는 곳: 메시지 창의 타일 01h부터 48개; 메시지 창의 타일 30h부터 21개.
tiles_b08_95D0:
        incbin "../data/bank08/b08_95D0_tiles_2bpp.bin"     ; 95D0
tiles_b08_98C0:
        incbin "../data/bank08/b08_98C0_tiles_2bpp.bin"     ; 98C0
        incbin "../data/bank08/b08_98D0_tiles_2bpp.bin"     ; 98D0

; ---- tiles_b08_9A10   9A10h-9A2Fh  (파일 11A10h, 32바이트)
; 8x8 타일 그림, 2bpp, 2개.
; 쓰는 곳: 메시지 창의 타일 45h부터 2개.
tiles_b08_9A10:
        incbin "../data/bank08/b08_9A10_tiles_2bpp.bin"     ; 9A10

; ---- tiles_b08_9A30   9A30h-9E2Fh  (파일 11A30h, 1024바이트)
; 8x8 타일 그림, 4bpp, 32개.
; 쓰는 곳: 공통 타일(load_common_tiles)의 타일 80h부터 32개; 공통 타일(load_common_tiles)의 타일 A0h부터 32개.
tiles_b08_9A30:
        incbin "../data/bank08/b08_9A30_tiles_4bpp.bin"     ; 9A30
tiles_b08_9DB0:
        incbin "../data/bank08/b08_9DB0_tiles_4bpp.bin"     ; 9DB0
        incbin "../data/bank08/b08_9E30_tiles_4bpp.bin"     ; 9E30

; ---- 뱅크 8 끝
