option casemap:none

DIB_RGB_COLORS  EQU     0
SRCCOPY         EQU     00CC0020h
BI_RGB			EQU		0

WS_OVERLAPPEDWINDOW EQU     0CF0000h
CW_USEDEFAULT       EQU     80000000h

WM_CREATE		EQU		1h
WM_DESTROY      EQU     2h
WM_PAINT        EQU     0Fh
WM_KEYDOWN      EQU     100h
WM_KEYUP		EQU		101h
WM_TIMER		EQU		113h

VK_LEFT			EQU		25h
VK_RIGHT		EQU		27h
VK_SPACE		EQU		20h
VK_ESCAPE       EQU     1Bh

TIMER_ID		EQU		1
FRAME_MS		EQU		16
PLAYER_SPEED	EQU		2
PLAYER_Y		EQU		185


MAX_BULLETS		EQU		4
BULLET_SPEED	EQU		5
BULLET_COOLDOWN	EQU		10

ENEMY_COLS      EQU     8 
ENEMY_ROWS      EQU     4
ENEMY_COUNT     EQU     ENEMY_COLS * ENEMY_ROWS     
ENEMY_SPACING_X EQU     28
ENEMY_SPACING_Y EQU     20
ENEMY_START_X   EQU     40  
ENEMY_START_Y   EQU     20  
ENEMY_STEP_X    EQU     2    
ENEMY_DROP_Y    EQU     4   
ENEMY_MOVE_DELAY EQU    8

CS_HREDRAW		EQU		2h
CS_VREDRAW		EQU		1h

IDI_APPLICATION EQU     32512
IDC_ARROW       EQU     32512
SCREEN_W		EQU		320
SCREEN_H		EQU		200
SCREEN_SIZE		EQU		SCREEN_W * SCREEN_H
SCALE_FACTOR	EQU		3

SW_SHOW			EQU		5


SPRITE_DESC STRUCT
	x		SWORD	?
	y		SWORD	?
	w		BYTE	?
	h		BYTE	?
	color_idx	BYTE	?
	active		BYTE	?
	data_ptr	QWORD	?
SPRITE_DESC ENDS


WNDCLASSEXA STRUCT
	cbSize			DWORD	?
	style			DWORD	?
	IpfnWndProc		QWORD	?
	cbClsExtra		DWORD	?
	cbWndExtra		DWORD	?
	hInstance		QWORD	?
	hIcon			QWORD	?
	hCursor			QWORD	?
	hbrBackground	QWORD	?
	IpszMenuName	QWORD	?
	IpszClassName	QWORD	?
	hIconSm			QWORD	?
WNDCLASSEXA ENDS

POINT STRUCT
	x_pos		DWORD	?
	y_pos		DWORD	?
POINT ENDS

RECT STRUCT
    left_       DWORD   ?
    top_        DWORD   ?
    right_      DWORD   ?
    bottom_     DWORD   ?
RECT ENDS

BITMAPINFOHEADER STRUCT
	biSize			DWORD	?
	biWidth			DWORD	?
	biHeight		DWORD	?
	biPlanes		WORD	?
	biBitCount		WORD	?
	biCompression	DWORD	?
	biSizeImage		DWORD	?
	biXPelsPerMeter	DWORD	?
	biYPelsPerMeter	DWORD	?
	biClrUsed		DWORD	?
	biClrImportant	DWORD	?
BITMAPINFOHEADER ENDS


BITMAPINFO STRUCT
	bmiHeader	BITMAPINFOHEADER <>
	bmiColors	DWORD	256 DUP(?)
BITMAPINFO ENDS

; 외부 함수들
EXTERN GetModuleHandleA:PROC
EXTERN ExitProcess:PROC
EXTERN RegisterClassExA:PROC
EXTERN CreateWindowExA:PROC
EXTERN ShowWindow:PROC
EXTERN UpdateWindow:PROC
EXTERN GetMessageA:PROC
EXTERN TranslateMessage:PROC
EXTERN DispatchMessageA:PROC
EXTERN DefWindowProcA:PROC
EXTERN PostQuitMessage:PROC
EXTERN BeginPaint:PROC
EXTERN EndPaint:PROC
EXTERN LoadIconA:PROC
EXTERN LoadCursorA:PROC
EXTERN AdjustWindowRect:PROC
EXTERN DestroyWindow:PROC
EXTERN GetStockObject:PROC
EXTERN StretchDIBits:PROC
EXTERN SetTimer:PROC
EXTERN KillTimer:PROC
EXTERN InvalidateRect:PROC

.data

wnd_class_name	BYTE	"RetroPixelWnd",0
wnd_title		BYTE	"Game",0
hInstance		QWORD	0
hWnd			QWORD	0
bmi				BITMAPINFO <>

key_state		BYTE	256 DUP(0)
dot_x			DWORD	160
dot_y			DWORD	100

palette			DWORD	0000000h
				DWORD	0FFFFFFh
				DWORD	00000FFh
				DWORD	000FF00h
				DWORD	0FF0000h
				DWORD	000FFFFh
				DWORD	0FF00FFh
				DWORD	0FFFF00h


player_bmp	BYTE	04h,00h
			BYTE	0Eh,00h
			BYTE	0Eh,00h
			BYTE	3Fh,80h
			BYTE	7Fh,0C0h
			BYTE	7Fh,0C0h
			BYTE	51h,40h
			BYTE	40h,40h

bullet_bmp	BYTE	0c0h,0c0h,0c0h,0c0h

enemy_a_bmp	BYTE	18h,3ch,7eh,0dbh,0ffh,5ah,81h,42h
enemy_b_bmp	BYTE	42h,24h,7eh,0dbh,0ffh,0ffh,66h,24h


player_desc	SPRITE_DESC <150,PLAYER_Y,11,8,7,1,0>
bullets		SPRITE_DESC	MAX_BULLETS DUP(<>)
enemies		SPRITE_DESC ENEMY_COUNT DUP(<>)

enemy_dir	DWORD	1
enemy_move_timer	DWORD	0

bullet_cooldown	DWORD	0

.data?
ALIGN 16
index_buf		BYTE	SCREEN_SIZE DUP(?)
ALIGN 16
frame_buf		DWORD	SCREEN_SIZE DUP(?)


.code

blit_sprite	PROC

	push	rbx
	push	rsi
	push	rdi
	push	rbp
	push	r12
	push	r13
	push	r14
	push	r15

	mov		rbp,rcx

    movsx   r12d, WORD PTR [rbp].SPRITE_DESC.x
    movsx   r13d, WORD PTR [rbp].SPRITE_DESC.y
    movzx   r14d, BYTE PTR [rbp].SPRITE_DESC.w
    movzx   r15d, BYTE PTR [rbp].SPRITE_DESC.h
    movzx   ebx, BYTE PTR [rbp].SPRITE_DESC.color_idx 
    mov     rsi, QWORD PTR [rbp].SPRITE_DESC.data_ptr 
 
    lea     eax, [r14d + 7]
    shr     eax, 3
    mov     ecx, eax
 
    xor     edi, edi
 
@blit_row:
    cmp     edi, r15d
    jge     @blit_done
 
    lea     eax, [r13d + edi]
    cmp     eax, 0
    jl      @blit_next_row
    cmp     eax, SCREEN_H
    jge     @blit_done 
 
    imul    eax, eax, SCREEN_W
    lea     r8, [index_buf]
    lea     r8, [r8 + rax] 
 
    xor     r9d, r9d
 
    push    rcx
    push    rsi 
 
@blit_col:
    cmp     r9d, r14d  
    jge     @blit_end_col
 
    mov     eax, r9d
    shr     eax, 3
    movzx   r10d, BYTE PTR [rsi + rax]  
 
    mov     eax, r9d
    and     eax, 7 
    mov     edx, 7
    sub     edx, eax 
 
    bt      r10d, edx
    jnc     @blit_skip   
 
    lea     eax, [r12d + r9d]  
    cmp     eax, 0
    jl      @blit_skip 
    cmp     eax, SCREEN_W
    jge     @blit_skip
 
    mov     BYTE PTR [r8 + rax], bl 
 
@blit_skip:
    inc     r9d                     
    jmp     @blit_col
 
@blit_end_col:
    pop     rsi                     
    pop     rcx                    
 
    movzx   eax, cl      
    add     rsi, rax
 
@blit_next_row:
    inc     edi       
    jmp     @blit_row

@blit_done:
	pop		r15
	pop		r14
	pop		r13
	pop		r12
	pop		rbp
	pop		rdi
	pop		rsi
	pop		rbx
	ret

blit_sprite ENDP


game_init PROC

	push	rdi
	push	r12
	push	r13
	sub		rsp,28h

	lea		rax,[player_bmp]
	mov		player_desc.data_ptr,rax

	; 총알 초기화
	lea		rdi,[bullets]
	mov		ecx,MAX_BULLETS

@init_bullets:

	mov		BYTE PTR [rdi].SPRITE_DESC.active,0
	mov		BYTE PTR [rdi].SPRITE_DESC.w,2
	mov		BYTE PTR [rdi].SPRITE_DESC.h,4
	mov		BYTE PTR [rdi].SPRITE_DESC.color_idx,1
	lea		rax,[bullet_bmp]
	mov		[rdi].SPRITE_DESC.data_ptr,rax

	add		rdi,SIZEOF SPRITE_DESC
	dec		ecx
	jnz		@init_bullets

    ; 적 초기화
    lea     rdi, [enemies]
    xor     r12d, r12d              
 
@init_row:
    cmp     r12d, ENEMY_ROWS
    jge     @init_enemies_done
 
    xor     r13d, r13d              
 
@init_col:
    cmp     r13d, ENEMY_COLS
    jge     @init_next_row
 
    mov     eax, r13d
    imul    eax, ENEMY_SPACING_X
    add     eax, ENEMY_START_X
    mov     WORD PTR [rdi].SPRITE_DESC.x, ax
 
    mov     eax, r12d
    imul    eax, ENEMY_SPACING_Y
    add     eax, ENEMY_START_Y
    mov     WORD PTR [rdi].SPRITE_DESC.y, ax
 
    mov     BYTE PTR [rdi].SPRITE_DESC.w, 8
    mov     BYTE PTR [rdi].SPRITE_DESC.h, 8
    mov     BYTE PTR [rdi].SPRITE_DESC.active, 1
 
    test    r12d, 1
    jnz     @type_b
 
    ; 짝수 행
    lea     rax, [enemy_a_bmp]
    mov     BYTE PTR [rdi].SPRITE_DESC.color_idx, 1     
    jmp     @set_enemy_type
 
@type_b:
    ; 홀수 행
    lea     rax, [enemy_b_bmp]
    mov     BYTE PTR [rdi].SPRITE_DESC.color_idx, 5     
 
@set_enemy_type:
    mov     [rdi].SPRITE_DESC.data_ptr, rax
 
    add     rdi, SIZEOF SPRITE_DESC
    inc     r13d
    jmp     @init_col
 
@init_next_row:
    inc     r12d
    jmp     @init_row
 
@init_enemies_done:

	add		rsp,28h
	pop		r13
	pop		r12
	pop		rdi
	ret

game_init ENDP


resolve_framebuffer PROC
    push    rsi
    push    rdi
    push    rbx

    lea     rsi, [index_buf]      
    lea     rdi, [frame_buf]      
    lea     rbx, [palette]        
    mov     ecx, SCREEN_SIZE      

@resolve_loop:
    movzx   eax, BYTE PTR [rsi]     
    and     eax, 07h                

    mov     eax, DWORD PTR [rbx + rax*4]

    mov     DWORD PTR [rdi], eax

    add     rsi, 1                  ; 소스: 1바이트씩 (인덱스 하나)
    add     rdi, 4                  ; 대상: 4바이트씩 (DWORD 하나)
    dec     ecx                     ; 남은 픽셀 수 감소
    jnz     @resolve_loop           ; 0이 아니면 계속

    pop     rbx
    pop     rdi
    pop     rsi
    ret
resolve_framebuffer ENDP


; 윈도우 콜백 처리
WndProc PROC

    push    rbp
    mov     rbp, rsp                
    push    r12                     
    sub     rsp, 208h               

    mov     [rbp-8], rcx            
    mov     DWORD PTR [rbp-12], edx 
    mov     [rbp-24], r8            
    mov     [rbp-32], r9            

    cmp     edx, WM_CREATE
    je      @on_create
    cmp     edx, WM_TIMER
    je      @on_timer
	
    cmp     edx, WM_PAINT
    je      @on_paint
    cmp     edx, WM_KEYDOWN
    je      @on_keydown
    cmp     edx, WM_KEYUP
    je      @on_keyup
    cmp     edx, WM_DESTROY
    je      @on_destroy
    jmp     @defproc

@on_create:	; 윈도우 생성시

	call	game_init

	mov		rcx, [rbp-8]
	mov		edx, TIMER_ID
	mov		r8d, FRAME_MS
	xor		r9,r9
	call	SetTimer
	xor		eax,eax
	jmp		@done

@on_timer:	; 매 프레임

	call	game_update
	call	game_render

	mov		rcx, [rbp-8]
	xor		edx,edx
	xor		r8d,r8d
	call	InvalidateRect

	xor		eax,eax
	jmp		@done

@on_paint:	; 윈도우 화면을 그리는 곳. 버퍼에 있는 그래픽 데이터를 실제로 그린다. 
    call    resolve_framebuffer

    mov     rcx, [rbp-8]            
    lea     rdx, [rbp-160]          
    call    BeginPaint
    mov     r12, rax                

    mov     rcx, r12                
    xor     edx, edx                
    xor     r8d, r8d                
    mov     r9d, SCREEN_W * SCALE_FACTOR    

    mov     DWORD PTR [rsp+20h], SCREEN_H * SCALE_FACTOR  
    mov     DWORD PTR [rsp+28h], 0          
    mov     DWORD PTR [rsp+30h], 0          
    mov     DWORD PTR [rsp+38h], SCREEN_W   
    mov     DWORD PTR [rsp+40h], SCREEN_H   
    lea     rax, [frame_buf]
    mov     QWORD PTR [rsp+48h], rax        
    lea     rax, [bmi]
    mov     QWORD PTR [rsp+50h], rax        
    mov     DWORD PTR [rsp+58h], DIB_RGB_COLORS 
    mov     DWORD PTR [rsp+60h], SRCCOPY    
    call    StretchDIBits

    mov     rcx, [rbp-8]
    lea     rdx, [rbp-160]
    call    EndPaint

    xor     eax, eax                ; 반환값 0 = "이 메시지를 처리했음"
    jmp     @done

@on_keydown:
    mov     r8, [rbp-24]  
	cmp		r8d,256
	jae		@defproc

	lea		rax,[key_state]
	mov		BYTE PTR [rax+r8],1

    cmp     r8d, VK_ESCAPE
    jne     @kd_done
    mov     rcx, [rbp-8]
    call    DestroyWindow          
@kd_done:
    xor     eax, eax
    jmp     @done

@on_keyup:
	mov		r8,[rbp-24]
	cmp		r8d,256
	jae		@defproc

	lea		rax,[key_state]
	mov		BYTE PTR [rax+r8],0

	xor		eax,eax
	jmp		@done

@on_destroy:
	xor		ecx,ecx
	call	PostQuitMessage
	xor		eax,eax
	jmp		@done

@defproc:
	mov     rcx, [rbp-8]            
    mov     edx, DWORD PTR [rbp-12] 
    mov     r8, [rbp-24]            
    mov     r9, [rbp-32]            
    call    DefWindowProcA

@done:
	add		rsp,208h
	pop		r12
	pop		rbp
	ret

WndProc ENDP

; 매 프레임 키 입력 처리
game_update PROC

    push    rbx
	push	r12
	push	r13
	push	r14
	push	r15
	sub		rsp,28h

	lea		rax,[key_state]
	cmp		BYTE PTR [rax + VK_LEFT], 0
	je		@no_left

	; 왼쪽 눌림
	movsx	ecx,player_desc.x
	sub		ecx,PLAYER_SPEED
	cmp		ecx,0
	jge		@store_left
	xor		ecx,ecx
@store_left:
	mov		player_desc.x,cx
@no_left:

	lea		rax,[key_state]
	cmp		BYTE PTR [rax + VK_RIGHT], 0
	je		@no_right

	; 오른쪽 눌림
	movsx	ecx,player_desc.x
	add		ecx,PLAYER_SPEED
	cmp		ecx,SCREEN_W -11
	jle		@store_right
	mov		ecx,SCREEN_W -11
@store_right:
	mov		player_desc.x,cx
@no_right:

    lea     rax, [key_state]
    cmp     BYTE PTR [rax + VK_SPACE], 0
    je      @no_fire                
 
    cmp     DWORD PTR [bullet_cooldown], 0
    jg      @no_fire                
 
    lea     r12, [bullets]          
    mov     r13d, MAX_BULLETS       
 
@find_bullet:
    cmp     BYTE PTR [r12].SPRITE_DESC.active, 0
    je      @fire_bullet            
    add     r12, SIZEOF SPRITE_DESC 
    dec     r13d
    jnz     @find_bullet
    jmp     @no_fire                
 
@fire_bullet:
    mov     BYTE PTR [r12].SPRITE_DESC.active, 1    
 
    movsx   eax, player_desc.x
    add     eax, 5
    mov     WORD PTR [r12].SPRITE_DESC.x, ax
 
    mov     WORD PTR [r12].SPRITE_DESC.y, PLAYER_Y - 4
 
    mov     DWORD PTR [bullet_cooldown], BULLET_COOLDOWN
 
@no_fire:
    cmp     DWORD PTR [bullet_cooldown], 0
    jle     @cd_done
    dec     DWORD PTR [bullet_cooldown]
@cd_done:
 
    lea     r12, [bullets]
    mov     r13d, MAX_BULLETS

@update_bullets:
    cmp     BYTE PTR [r12].SPRITE_DESC.active, 0
    je      @next_bullet            
 
    movsx   eax, [r12].SPRITE_DESC.y
    sub     eax, BULLET_SPEED
 
    cmp     eax, -4
    jle     @deactivate_bullet
 
    mov     WORD PTR [r12].SPRITE_DESC.y, ax

    ; 총알과 적 충돌 검사
    lea     r14,[enemies]
    mov     r15d, ENEMY_COUNT

@check_enemy:

    cmp     BYTE PTR [r14].SPRITE_DESC.active,0
    je      @next_enemy_check

    mov     rcx,r12
    mov     rdx,r14
    call    check_collision
    test    eax,eax
    jz      @next_enemy_check

    ; 충돌
    mov     BYTE PTR [r14].SPRITE_DESC.active,0
    mov     BYTE PTR [r12].SPRITE_DESC.active,0
    jmp     @next_bullet

@next_enemy_check:
    add     r14,SIZEOF SPRITE_DESC
    dec     r15d
    jnz     @check_enemy

    jmp     @next_bullet
 
@deactivate_bullet:
    mov     BYTE PTR [r12].SPRITE_DESC.active, 0    
 
@next_bullet:
    add     r12, SIZEOF SPRITE_DESC
    dec     r13d
    jnz     @update_bullets

    ; 적 이동
 
    inc     DWORD PTR [enemy_move_timer]
    mov     eax, [enemy_move_timer]
    cmp     eax, ENEMY_MOVE_DELAY
    jl      @no_enemy_move          
 
    mov     DWORD PTR [enemy_move_timer], 0
 
    lea     r14, [enemies]
    mov     r15d, ENEMY_COUNT
    xor     ebx, ebx                
 
@edge_check:
    cmp     BYTE PTR [r14].SPRITE_DESC.active, 0
    je      @next_edge           
 
    movsx   eax, [r14].SPRITE_DESC.x
    mov     edx, [enemy_dir]
    imul    edx, ENEMY_STEP_X
    add     eax, edx                
 
    cmp     eax, SCREEN_W - 10
    jg      @set_reverse
 
    cmp     eax, 2
    jl      @set_reverse
 
    jmp     @next_edge
 
@set_reverse:
    mov     ebx, 1                  
 
@next_edge:
    add     r14, SIZEOF SPRITE_DESC
    dec     r15d
    jnz     @edge_check
 
    lea     r14, [enemies]
    mov     r15d, ENEMY_COUNT
 
@move_enemies:
    cmp     BYTE PTR [r14].SPRITE_DESC.active, 0
    je      @next_move
 
    test    ebx, ebx
    jnz     @drop_down              
 
    movsx   eax, [r14].SPRITE_DESC.x
    mov     edx, [enemy_dir]
    imul    edx, ENEMY_STEP_X
    add     eax, edx
    mov     WORD PTR [r14].SPRITE_DESC.x, ax
    jmp     @next_move
 
@drop_down:
    movsx   eax, [r14].SPRITE_DESC.y
    add     eax, ENEMY_DROP_Y
    mov     WORD PTR [r14].SPRITE_DESC.y, ax
 
@next_move:
    add     r14, SIZEOF SPRITE_DESC
    dec     r15d
    jnz     @move_enemies
 
    test    ebx, ebx
    jz      @no_enemy_move
    neg     DWORD PTR [enemy_dir]   
 
@no_enemy_move:

	add		rsp,28h
	pop		r15
	pop		r14
	pop		r13
	pop		r12
	pop		rbx

	ret

game_update ENDP


; 화면 렌더링. 현재 위치에 플레이어 찍기, 총알 출력
game_render PROC

	push	rbx
	push	r12
	sub		rsp,28h
	xor		ecx,ecx
	call	clear_screen

	lea		rcx,[player_desc]
	call	blit_sprite

	lea		r12,[bullets]
	mov		ebx,MAX_BULLETS

@draw_bullets:
	cmp		BYTE PTR [r12].SPRITE_DESC.active, 0
	je		@skip_bullet

	mov		rcx,r12
	call	blit_sprite

@skip_bullet:
	add		r12,SIZEOF SPRITE_DESC
	dec		ebx
	jnz		@draw_bullets

    ; 적 표시

    lea     r12, [enemies]
    mov     ebx, ENEMY_COUNT
@draw_enemies:
    cmp     BYTE PTR [r12].SPRITE_DESC.active, 0
    je      @skip_enemy
    mov     rcx, r12
    call    blit_sprite
@skip_enemy:
    add     r12, SIZEOF SPRITE_DESC
    dec     ebx
    jnz     @draw_enemies

	add		rsp,28h
	pop		r12
	pop		rbx
	ret
game_render ENDP

clear_screen PROC

	push	rdi
	lea		rdi,[index_buf]

	movzx	eax,cl
	mov		ah,al
	movzx	rdx,ax
	shl		rax,16
	or		rax,rdx
	mov		rdx,rax
	shl		rax,32
	or		rax,rdx

	mov		ecx,SCREEN_SIZE/8
	rep		stosq

	pop		rdi
	ret

clear_screen ENDP

; 점 찍는 루틴
put_pixel PROC

	; 화면 밖이면 무시
	cmp		ecx, SCREEN_W
	jae		@pp_skip
	cmp		edx, SCREEN_H
	jae		@pp_skip

	; 좌표 계산
	imul	eax,edx, SCREEN_W
	add		eax,ecx

	; 픽셀 쓰기
	lea		rdx, [index_buf]
	mov		BYTE PTR [rdx+rax], r8b

@pp_skip:
	ret
put_pixel ENDP

; 충돌 검사
check_collision PROC

    movsx   eax, WORD PTR [rcx].SPRITE_DESC.x     
    movsx   r8d, WORD PTR [rcx].SPRITE_DESC.y     
    movzx   r9d, BYTE PTR [rcx].SPRITE_DESC.w       
    movzx   r10d, BYTE PTR [rcx].SPRITE_DESC.h      
 
    lea     ecx, [eax + r9d]                         
    movsx   r11d, WORD PTR [rdx].SPRITE_DESC.x      
    cmp     ecx, r11d
    jle     @no_hit                                  
 
    movzx   ecx, BYTE PTR [rdx].SPRITE_DESC.w       
    lea     ecx, [r11d + ecx]                      
    cmp     ecx, eax
    jle     @no_hit                                  
 
    lea     ecx, [r8d + r10d]                        
    movsx   r11d, WORD PTR [rdx].SPRITE_DESC.y       
    cmp     ecx, r11d
    jle     @no_hit                                  
 
    movzx   ecx, BYTE PTR [rdx].SPRITE_DESC.h       
    lea     ecx, [r11d + ecx]                        
    cmp     ecx, r8d
    jle     @no_hit                                  
 
    ; 충돌
    mov     eax, 1
    ret
 
@no_hit:
    xor     eax, eax
    ret

check_collision ENDP

main PROC

	push	rbp
	mov		rbp, rsp
	sub		rsp, 300h

	xor		ecx,ecx
	call	GetModuleHandleA
	mov		[hInstance], rax

	; BitmapInfo 초기화

	lea		rcx, [bmi]
	mov		DWORD PTR [rcx].BITMAPINFO.bmiHeader.biSize , SIZEOF BITMAPINFOHEADER
	mov		DWORD PTR [rcx].BITMAPINFO.bmiHeader.biWidth , SCREEN_W
	mov		DWORD PTR [rcx].BITMAPINFO.bmiHeader.biHeight , -SCREEN_H
	mov		WORD PTR [rcx].BITMAPINFO.bmiHeader.biPlanes , 1
	mov		WORD PTR [rcx].BITMAPINFO.bmiHeader.biBitCount , 32
	mov		DWORD PTR [rcx].BITMAPINFO.bmiHeader.biCompression , BI_RGB


	; 윈도우 클래스 등록
	lea		r12,[rbp-112]

	mov		rdi,r12
	mov		ecx, SIZEOF WNDCLASSEXA
	xor		eax,eax
	rep		stosb

	mov		DWORD PTR [r12].WNDCLASSEXA.cbSize, SIZEOF WNDCLASSEXA
	mov		DWORD PTR [r12].WNDCLASSEXA.style, CS_HREDRAW OR CS_VREDRAW

	; 윈도우 콜백 등록
	lea		rax, WndProc
	mov		[r12].WNDCLASSEXA.IpfnWndProc, rax
	mov		rax, [hInstance]
	mov		[r12].WNDCLASSEXA.hInstance, rax

	; 윈도우 아이콘 로드
	xor		ecx,ecx
	mov		edx, IDI_APPLICATION
	call	LoadIconA
	mov		[r12].WNDCLASSEXA.hIcon,rax

	; 윈도우 커서 로드
	xor		ecx,ecx
	mov		edx, IDC_ARROW
	call	LoadCursorA
	mov		[r12].WNDCLASSEXA.hCursor , rax

	mov		ecx,4
	call	GetStockObject
	mov		[r12].WNDCLASSEXA.hbrBackground, rax

	; 클래스 등록
	lea		rax, [wnd_class_name]
	mov		[r12].WNDCLASSEXA.IpszClassName, rax

	mov		rcx,r12
	call	RegisterClassExA
	test	eax,eax
	jz		@exit

	; 윈도우 크기 계산 & 생성

    lea     rcx, [rbp - 128]        
    mov     DWORD PTR [rcx].RECT.left_, 0
    mov     DWORD PTR [rcx].RECT.top_, 0
    mov     DWORD PTR [rcx].RECT.right_, SCREEN_W * SCALE_FACTOR   
    mov     DWORD PTR [rcx].RECT.bottom_, SCREEN_H * SCALE_FACTOR  
    mov     edx, WS_OVERLAPPEDWINDOW
    xor     r8d, r8d                
    call    AdjustWindowRect

    lea     rsi, [rbp - 128]
    mov     eax, [rsi].RECT.right_
    sub     eax, [rsi].RECT.left_   
    mov     r13d, eax               
    mov     eax, [rsi].RECT.bottom_
    sub     eax, [rsi].RECT.top_    
    mov     r14d, eax               

    xor     ecx, ecx                
    lea     rdx, [wnd_class_name]   
    lea     r8, [wnd_title]         
    mov     r9d, WS_OVERLAPPEDWINDOW 

    mov     DWORD PTR [rsp+20h], CW_USEDEFAULT  
    mov     DWORD PTR [rsp+28h], CW_USEDEFAULT  
    mov     DWORD PTR [rsp+30h], r13d           
    mov     DWORD PTR [rsp+38h], r14d           
    mov     QWORD PTR [rsp+40h], 0              
    mov     QWORD PTR [rsp+48h], 0              
    mov     rax, [hInstance]
    mov     QWORD PTR [rsp+50h], rax            
    mov     QWORD PTR [rsp+58h], 0              
    call    CreateWindowExA
    test    rax, rax               
    jz      @exit
    mov     [hWnd], rax            

	; 윈도우 표시

	mov		rcx, rax
	mov		edx, SW_SHOW
	call	ShowWindow
	mov		rcx, [hWnd]
	call	UpdateWindow

@msg_loop:		; 루프 대기. esc가 눌릴때까지
	lea		rcx, [rbp-200]
	xor		edx,edx
	xor		r8d,r8d
	xor		r9d,r9d
	call	GetMessageA
	test	eax,eax
	jle		@exit

	lea		rcx, [rbp-200]
	call	DispatchMessageA

	jmp		@msg_loop

@exit:
	xor		ecx,ecx
	call	ExitProcess

main ENDP

END
