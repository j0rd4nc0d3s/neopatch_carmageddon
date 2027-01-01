# The code that the patch adds to the game: choice of resolution and position of the HUD.
#
# This file documents the "New code" part of patch/carma3dfx.txt, which has it already assembled.
# It is not needed to build the patcher. tests/test_newcode.py assembles it (GNU as) and checks that
# the definition contains exactly this code.
#
# In the external view the race uses the whole screen. Everything the game draws in 2D (HUD, menus,
# map, cockpit) still believes that the screen is 640x480, but that screen ("hud") is a window
# inside the real one. Menus, map and cockpit are centred. In the external view the window is moved
# before each part of the HUD is drawn, so the part lands on the edge or corner where it belongs.
#
# Addresses are those of the game once loaded. ebx points to VAR, the variables of this code.
.intel_syntax noprefix
.set VAR,0x16bb6c
.set oHUD,0
.set oVIEWW,8
.set oVIEWH,12
.set oWY,16
.set oWX2,20
.set oCX,24                     # margin that centres the window: (width-640)/2
.set oCY,28                     # (height-480)/2
.set oBACK,0x192318-VAR
.set oRENDER,0x192310-VAR
.set oPRATCAM,0x172b20-VAR
.set oMAP,0x192350-VAR
.set oTYPE,0x1ab5ac-VAR         # data from grSstQueryHardware
.set oREV,0x1ab5b4-VAR
.set oSLI,0x1ab5bc-VAR
.set WINOPEN,0x1342a7
.set INIT,0x58f28
.set CAMERA,0x60638
.set TICKS,0xc7b68
.set PMSUB,0xf3a20
.set PMFILL,0xf3fb0
.set RECTFILL,0xf42a0
.set oREAL,0x192444-VAR
.set oCOCKPIT,0x18ed94-VAR
.set DIMRECT,0x4c4fc
.set oOFFB,4                    # offset of the window in the frame buffer, in bytes
.set LOCK,0xf48c0
.set UNLOCK,0xf48e8
.macro base
    .byte 0xbb                  # mov ebx,VAR
    .long VAR
.endm
.macro base_edx
    .byte 0xba                  # mov edx,VAR
    .long VAR
.endm

# --- frame buffer -----------------------------------------------------------
# The game locks and unlocks the frame buffer on every frame and its address may change,
# so the pointer of the window is worked out again every time.
# ebx = VAR; changes eax, ecx, esi and edi
sync:
    mov esi,[ebx+oREAL]
    {disp8} mov edi,[ebx+oHUD]
    test edi,edi                # window not created yet
    je 2f
    cmp edi,esi                 # window = screen (640x480)
    je 2f
    mov eax,[esi+8]
    test eax,eax
    je 1f
    movsx ecx,word ptr [esi+0x28]
    mov [edi+0x28],cx           # same bytes per line
    imul ecx,[ebx+oWY]
    add ecx,[ebx+oWX2]
    mov [ebx+oOFFB],ecx
    add eax,ecx                 # pointer and selector
    mov ecx,[esi+0xc]
    mov [edi+0xc],ecx
1:  mov [edi+8],eax             # 0 if it is not locked
2:  ret

.balign 4,0x90
lock_screen:
    push [esp+8]
    push [esp+8]
    call LOCK
    add esp,8
    pushad
    base
    call sync
    popad
    ret

.balign 4,0x90
unlock_screen:
    push [esp+4]
    call UNLOCK
    add esp,4
    pushad
    base
    call sync
    popad
    ret

.balign 4,0x90
fill:                           # clearing the whole window: clears the whole screen
    push ebx
    push eax
    base
    mov eax,[esp+12]
    {disp8} cmp eax,[ebx+oHUD]
    jne 1f
    mov eax,[ebx+oREAL]
    mov [esp+12],eax
1:  pop eax
    pop ebx
    jmp PMFILL

# Two routines of the driver add the position of the window to a pointer that already has it:
# it is subtracted here.
.balign 4,0x90
rect_pixels:
    mov ebx,[ebp+8]
    test ebx,ebx
    je 2f
    push eax
    push edx
    base_edx
    {disp8} mov eax,[edx+oHUD]
    test eax,eax
    je 1f
    cmp ebx,[eax+8]
    jne 1f
    sub ebx,[edx+oOFFB]
1:  pop edx
    pop eax
    test ebx,ebx
2:  ret

.balign 4,0x90
dot_pixels:
    mov ecx,[ebx+8]
    test ecx,ecx
    je 2f
    push eax
    push edx
    base_edx
    {disp8} mov eax,[edx+oHUD]
    test eax,eax
    je 1f
    cmp ecx,[eax+8]
    jne 1f
    sub ecx,[edx+oOFFB]
1:  pop edx
    pop eax
    test ecx,ecx
2:  ret

# --- HUD --------------------------------------------------------------------
.org 0x134800-0x1345d0
# eax,ecx = point in 640x480 -> eax,edx = window position
anchor:
    xor edx,edx
    cmp ecx,160
    jl 1f
    mov edx,[ebx+oCY]
    cmp ecx,320
    jl 1f
    add edx,edx
1:  xor ecx,ecx
    cmp eax,214
    jl 2f
    mov ecx,[ebx+oCX]
    cmp eax,426
    jl 2f
    add ecx,ecx
2:  mov eax,ecx
    ret

# moves the window to eax,edx with width ebp; in the cockpit view it is always centred
window:
    mov esi,[ebx+oHUD]
    cmp esi,[ebx+oREAL]
    je 9f
    cmp dword ptr [ebx+oCOCKPIT],0
    je 1f
    mov eax,[ebx+oCX]
    mov edx,[ebx+oCY]
    mov ebp,640
1:  mov [esi+0x30],ax
    mov [esi+0x32],dx
    mov [esi+0x34],bp
    add eax,eax
    mov [ebx+oWX2],eax
    mov [ebx+oWY],edx
    call sync
9:  ret

# picks the corner of a large instrument at (eax,ecx) by quadrants
corner:
    xor edx,edx
    cmp ecx,200
    jl 1f
    mov edx,[ebx+oCY]
    add edx,edx
1:  cmp eax,280
    mov eax,0
    jl 2f
    mov eax,[ebx+oCX]
    add eax,eax
2:  ret

.globl h_open,h_init,h_view,h_mirror,h_frame,h_border
.globl h_dim,h_damage,h_pratcam,h_heads,h_slot,h_panels,h_tacho,h_centre,h_powerups
h_dim:                          # (pm,x0,y0,x1,y1,border)
    pushad
    base
    mov eax,[esp+32+8]
    add eax,[esp+32+16]
    sar eax,1
    mov ecx,[esp+32+12]
    add ecx,[esp+32+20]
    sar ecx,1
    call anchor
    mov ebp,640
    call window
    popad
    jmp DIMRECT

h_damage:
    pushad
    base
    mov eax,[ebx+0x18f3c0-VAR]  # common origin (usually 0)...
    mov ecx,[ebx+0x18f3c4-VAR]
    add eax,[ebx+0x18f53c-VAR]  # ...plus the position of the first part
    add ecx,[ebx+0x18f540-VAR]
    call corner
    mov ebp,640
    call window
    popad
    jmp 0x4e1e8

h_tacho:
    pushad
    base
    mov eax,[ebx+0x18f2dc-VAR]
    mov ecx,[ebx+0x18f2e4-VAR]
    call corner
    mov ebp,640
    call window
    popad
    jmp 0x4e528

h_pratcam:                      # slides in from a side: top, on that side
    pushad
    base
    xor eax,eax
    cmp dword ptr [ebx+0x18f274-VAR],320
    jl 1f
    mov eax,[ebx+oCX]
    add eax,eax
1:  xor edx,edx
    mov ebp,640
    call window
    popad
    jmp 0xaa8b0

centre:
    pushad
    base
    mov eax,[ebx+oCX]
    mov edx,[ebx+oCY]
    mov ebp,640
    call window
    popad
    ret

h_heads:
    call centre
    jmp 0x4cad8

h_centre:
    call centre
    jmp 0x4f168

h_panels:                       # armour, power and offensive: right edge
    pushad
    base
    mov eax,[ebx+oCX]
    add eax,eax
    mov edx,[ebx+oCY]
    mov ebp,640
    call window
    popad
    call 0x4ca34
    jmp centre

h_powerups:                     # left edge
    pushad
    base
    xor eax,eax
    mov edx,[ebx+oCY]
    mov ebp,640
    call window
    popad
    call 0xa758c
    jmp centre

# one message: [ebp-0x1c] record, [ebp-0x24] horizontal offset
h_slot:
    pushad
    base
    mov dword ptr [ebp-0x24],0
    mov esi,[ebp-0x1c]
    cmp dword ptr [esi],4
    jne 1f
    mov ecx,[esi+8]             # caption that crosses the screen: full width
    mov eax,320
    call anchor
    cmp dword ptr [ebx+oCOCKPIT],0
    jne 5f
    mov edi,[ebx+oHUD]
    cmp edi,[ebx+oREAL]
    je 5f
    mov eax,[ebx+oCX]
    mov [ebp-0x24],eax
    xor eax,eax
    mov ebp,[ebx+oVIEWW]
    jmp 6f
1:  cmp dword ptr [esi+0x1c],0
    je 2f
    mov eax,[esi+0x20]          # with its own background
    add eax,[esi+0x28]
    sar eax,1
    mov ecx,[esi+0x24]
    add ecx,[esi+0x2c]
    sar ecx,1
    jmp 4f
2:  mov eax,[esi+0xc]
    mov ecx,[esi+8]
    xor edi,edi                 # inside a shared background: move with it
3:  cmp edi,[ebx+0x18f3d0-VAR]
    jge 4f
    cmp eax,[ebx+edi*4+0x18f3d8-VAR]
    jl 7f
    cmp ecx,[ebx+edi*4+0x18f3f8-VAR]
    jl 7f
    cmp eax,[ebx+edi*4+0x18f418-VAR]
    jg 7f
    cmp ecx,[ebx+edi*4+0x18f438-VAR]
    jg 7f
    mov eax,[ebx+edi*4+0x18f3d8-VAR]
    add eax,[ebx+edi*4+0x18f418-VAR]
    sar eax,1
    mov ecx,[ebx+edi*4+0x18f3f8-VAR]
    add ecx,[ebx+edi*4+0x18f438-VAR]
    sar ecx,1
    jmp 4f
7:  inc edi
    jmp 3b
4:  call anchor
5:  mov ebp,640
6:  call window
    popad
    mov eax,[ebp-0x1c]
    cmp dword ptr [eax+0x1c],0
    ret

# --- resolution -------------------------------------------------------------
# replaces grSstWinOpen(window,resolution,refresh,color,origin,2,1) inside the
# driver; edi = chosen mode: +0xc width, +0x10 height, +0x3c resolution.
# Glide does not always report the real type: the chip revision tells models apart
#   Voodoo 1 < 0x80 <= Voodoo 2 < 0x1000 <= Banshee, Voodoo 3 and later
h_open:
    push ebx
    push esi
    base
    xor esi,esi                 # 0: 640x480, like the original
    mov eax,[ebx+oTYPE]
    cmp eax,4
    jge 3f
    cmp eax,3                   # Voodoo 2 reported as such
    je 2f
    test eax,eax                # 1 and 2: Voodoo Rush
    jnz 5f
    mov eax,[ebx+oREV]
    cmp eax,0x1000
    jge 3f
    cmp eax,0x80
    jl 5f
2:  inc esi                     # 1: 800x600, a single Voodoo 2
    cmp dword ptr [ebx+oSLI],0
    je 5f
    inc esi                     # 2: 1024x768, SLI
    jmp 5f
3:  mov esi,2
5:  test esi,esi
    jz 8f
    mov eax,8
    cmp esi,1
    je 6f
    mov eax,12
6:  .rept 5
    push [esp+36]
    .endr
    push eax
    push [esp+36]
    call WINOPEN
    test eax,eax
    jnz 7f
    dec esi                     # it failed: try the next lower one
    jmp 5b
7:  mov dword ptr [edi+0xc],800
    mov dword ptr [edi+0x10],600
    mov dword ptr [edi+0x3c],8
    cmp esi,1
    je 9f
    mov dword ptr [edi+0xc],1024
    mov dword ptr [edi+0x10],768
    mov dword ptr [edi+0x3c],12
9:  mov eax,1
    pop esi
    pop ebx
    ret 28
8:  pop esi
    pop ebx
    jmp WINOPEN

# after InitRenderScreen: creates the centred window if the screen is larger
h_init:
    call INIT
    pushad
    base
    mov esi,[ebx+oREAL]
    mov [ebx+oHUD],esi
    xor eax,eax
    mov [ebx+oCX],eax
    mov [ebx+oCY],eax
    mov [ebx+oWX2],eax
    mov [ebx+oWY],eax
    movzx ecx,word ptr [esi+0x34]
    movzx edx,word ptr [esi+0x36]
    mov [ebx+oVIEWW],ecx
    mov [ebx+oVIEWH],edx
    cmp ecx,640
    jle 1f
    sub ecx,640
    sar ecx,1
    sub edx,480
    sar edx,1
    push 480
    push 640
    push edx
    push ecx
    push esi
    mov [ebx+oCX],ecx
    mov [ebx+oCY],edx
    add ecx,ecx
    mov [ebx+oWX2],ecx
    mov [ebx+oWY],edx
    call PMSUB
    add esp,20
    test eax,eax
    jz 1f
    mov [ebx+oHUD],eax
    call sync
1:  mov eax,[ebx+oHUD]
    mov [ebx+oBACK],eax
    popad
    ret

# adds the position of the centred window to that of eax
shift:
    mov ecx,[ebx+oCX]
    add [eax+0x30],cx
    mov ecx,[ebx+oCY]
    add [eax+0x32],cx
    ret

h_view:                         # partial 3D view (cockpit, map)
    call CAMERA
    pushad
    base
    mov esi,[ebx+oREAL]
    cmp esi,[ebx+oHUD]
    je 1f
    mov eax,[ebx+oRENDER]
    mov cx,[eax+0x34]
    cmp cx,[esi+0x34]
    je 1f
    call shift
1:  popad
    ret

h_mirror:                       # the mirror sets its position on every frame
    pushad
    base
    mov eax,[ebx+oPRATCAM]
    call shift                  # at 640x480 the margin is 0
    popad
    jmp PMFILL

h_frame:                        # in the cockpit view, clears outside the window
    pushad
    base
    cmp dword ptr [ebx+oCOCKPIT],0
    je 1f
    cmp dword ptr [ebx+oMAP],0
    jne 1f
    call clear
1:  popad
    jmp TICKS

h_border:                       # menus and map: clears the whole screen
    pushad
    base
    call clear
    popad
    jmp RECTFILL

clear:                          # nothing to clear without a margin
    mov eax,[ebx+oREAL]
    cmp eax,[ebx+oHUD]
    je 1f
    push 0
    push eax
    call PMFILL
    add esp,8
1:  ret
