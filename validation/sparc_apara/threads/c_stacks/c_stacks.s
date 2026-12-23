	.file	"c_stacks.c"
	.section	".text"
	.align 4
	.type	__ajit_store_word_mmu_bypass__, #function
	.proc	020
__ajit_store_word_mmu_bypass__:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+68], %g1
	ld	[%fp+72], %g2
! 35 "/media/nehak/work/1_Research/SparcV8_model.git/compiler/include/ajit_access_routines.h" 1
	sta %g1, [%g2] 32
! 0 "" 2
	restore
	jmp	%o7+8
	 nop
	.size	__ajit_store_word_mmu_bypass__, .-__ajit_store_word_mmu_bypass__
	.align 4
	.type	__ajit_load_word_mmu_bypass__, #function
	.proc	016
__ajit_load_word_mmu_bypass__:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
! 41 "/media/nehak/work/1_Research/SparcV8_model.git/compiler/include/ajit_access_routines.h" 1
	lda [%g1] 32, %g1
! 0 "" 2
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	__ajit_load_word_mmu_bypass__, .-__ajit_load_word_mmu_bypass__
	.align 4
	.type	report_and_halt, #function
	.proc	020
report_and_halt:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+72], %g1
	cmp	%g1, 31
	bgu	.LL6
	 nop
	ld	[%fp+72], %g1
	mov	1, %g2
	sll	%g2, %g1, %g1
	add	%g1, -1, %g1
	b	.LL7
	 nop
.LL6:
	mov	-1, %g1
.LL7:
	st	%g1, [%fp-8]
	ld	[%fp+68], %g2
	ld	[%fp-8], %g1
	xor	%g2, %g1, %g1
	subcc	%g0, %g1, %g0
	subx	%g0, -1, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	ld	[%fp+68], %g2
! 29 "validation/sparc_apara/threads/c_stacks/../../../C/devices/devices_common.h" 1
	mov %g1, %o0
	mov %g2, %o1
	ta 0
! 0 "" 2
.LL8:
	b	.LL8
	 nop
	.size	report_and_halt, .-report_and_halt
	.align 4
	.type	apara_ccu_read, #function
	.proc	016
apara_ccu_read:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+68], %g2
	sethi	%hi(134213632), %g1
	add	%g2, %g1, %g1
	sll	%g1, 3, %g2
	ld	[%fp+72], %g1
	add	%g2, %g1, %g1
	sll	%g1, 2, %g1
	mov	%g1, %o0
	call	__ajit_load_word_mmu_bypass__, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	apara_ccu_read, .-apara_ccu_read
	.align 4
	.type	apara_ccu_write, #function
	.proc	020
apara_ccu_write:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	ld	[%fp+68], %g2
	sethi	%hi(134213632), %g1
	add	%g2, %g1, %g1
	sll	%g1, 3, %g2
	ld	[%fp+72], %g1
	add	%g2, %g1, %g1
	sll	%g1, 2, %g1
	ld	[%fp+76], %o0
	mov	%g1, %o1
	call	__ajit_store_word_mmu_bypass__, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	apara_ccu_write, .-apara_ccu_write
	.align 4
	.type	apara_dma_read, #function
	.proc	016
apara_dma_read:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+68], %g2
	sethi	%hi(134213632), %g1
	or	%g1, 256, %g1
	add	%g2, %g1, %g1
	sll	%g1, 3, %g2
	ld	[%fp+72], %g1
	add	%g2, %g1, %g1
	sll	%g1, 2, %g1
	mov	%g1, %o0
	call	__ajit_load_word_mmu_bypass__, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	apara_dma_read, .-apara_dma_read
	.align 4
	.type	apara_dma_write, #function
	.proc	020
apara_dma_write:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	ld	[%fp+68], %g2
	sethi	%hi(134213632), %g1
	or	%g1, 256, %g1
	add	%g2, %g1, %g1
	sll	%g1, 3, %g2
	ld	[%fp+72], %g1
	add	%g2, %g1, %g1
	sll	%g1, 2, %g1
	ld	[%fp+76], %o0
	mov	%g1, %o1
	call	__ajit_store_word_mmu_bypass__, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	apara_dma_write, .-apara_dma_write
	.align 4
	.type	apara_ccu_start_command, #function
	.proc	020
apara_ccu_start_command:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	ld	[%fp+72], %g1
	sll	%g1, 8, %g2
	ld	[%fp+76], %g1
	or	%g2, %g1, %g1
	or	%g1, 17, %g1
	ld	[%fp+68], %o0
	mov	0, %o1
	mov	%g1, %o2
	call	apara_ccu_write, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	apara_ccu_start_command, .-apara_ccu_start_command
	.align 4
	.type	apara_ccu_command_done, #function
	.proc	04
apara_ccu_command_done:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %o0
	mov	0, %o1
	call	apara_ccu_read, 0
	 nop
	mov	%o0, %g1
	and	%g1, 4, %g1
	xor	%g1, 0, %g1
	subcc	%g0, %g1, %g0
	addx	%g0, 0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	apara_ccu_command_done, .-apara_ccu_command_done
	.align 4
	.type	apara_ccu_command, #function
	.proc	020
apara_ccu_command:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+68], %o0
	ld	[%fp+72], %o1
	mov	0, %o2
	call	apara_ccu_start_command, 0
	 nop
.LL23:
	ld	[%fp+68], %o0
	call	apara_ccu_command_done, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	be	.LL23
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	apara_ccu_command, .-apara_ccu_command
	.align 4
	.type	apara_write_imem, #function
	.proc	020
apara_write_imem:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	mov	0, %o0
	mov	2, %o1
	ld	[%fp+68], %o2
	call	apara_ccu_write, 0
	 nop
	mov	0, %o0
	mov	3, %o1
	ld	[%fp+72], %o2
	call	apara_ccu_write, 0
	 nop
	mov	0, %o0
	mov	2, %o1
	call	apara_ccu_command, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	apara_write_imem, .-apara_write_imem
	.align 4
	.type	apara_load_program, #function
	.proc	020
apara_load_program:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%g0, [%fp-4]
	b	.LL28
	 nop
.LL29:
	ld	[%fp-4], %g1
	sll	%g1, 2, %g1
	ld	[%fp+68], %g2
	add	%g2, %g1, %g1
	ld	[%g1], %g1
	ld	[%fp-4], %o0
	mov	%g1, %o1
	call	apara_write_imem, 0
	 nop
	ld	[%fp-4], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-4]
.LL28:
	ld	[%fp-4], %g2
	ld	[%fp+72], %g1
	cmp	%g2, %g1
	blu	.LL29
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	apara_load_program, .-apara_load_program
	.align 4
	.type	apara_write_thread_register, #function
	.proc	020
apara_write_thread_register:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	std	%i2, [%fp-8]
	ld	[%fp+68], %o0
	mov	2, %o1
	ld	[%fp+72], %o2
	call	apara_ccu_write, 0
	 nop
	ld	[%fp-8], %g1
	srl	%g1, 0, %l1
	mov	0, %l0
	mov	%l1, %g1
	ld	[%fp+68], %o0
	mov	6, %o1
	mov	%g1, %o2
	call	apara_ccu_write, 0
	 nop
	ld	[%fp-4], %g1
	ld	[%fp+68], %o0
	mov	7, %o1
	mov	%g1, %o2
	call	apara_ccu_write, 0
	 nop
	ld	[%fp+68], %o0
	mov	6, %o1
	call	apara_ccu_command, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	apara_write_thread_register, .-apara_write_thread_register
	.align 4
	.type	apara_start_thread, #function
	.proc	020
apara_start_thread:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+68], %o0
	mov	1, %o1
	ld	[%fp+72], %o2
	call	apara_ccu_write, 0
	 nop
	ld	[%fp+68], %o0
	mov	4, %o1
	call	apara_ccu_command, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	apara_start_thread, .-apara_start_thread
	.align 4
	.type	apara_start_c_thread, #function
	.proc	020
apara_start_c_thread:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	ld	[%fp+76], %g1
	mov	0, %g2
	mov	%g1, %g3
	ld	[%fp+68], %o0
	mov	31, %o1
	mov	%g2, %o2
	mov	%g3, %o3
	call	apara_write_thread_register, 0
	 nop
	ld	[%fp+68], %o0
	ld	[%fp+72], %o1
	call	apara_start_thread, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	apara_start_c_thread, .-apara_start_c_thread
	.align 4
	.type	apara_poll_thread, #function
	.proc	016
apara_poll_thread:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %o0
	mov	7, %o1
	call	apara_ccu_command, 0
	 nop
	ld	[%fp+68], %o0
	mov	5, %o1
	call	apara_ccu_read, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	apara_poll_thread, .-apara_poll_thread
	.align 4
	.type	apara_wait_thread, #function
	.proc	016
apara_wait_thread:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
.LL40:
	ld	[%fp+68], %o0
	call	apara_poll_thread, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	cmp	%g1, 0
	bge	.LL40
	 nop
	ld	[%fp-4], %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	apara_wait_thread, .-apara_wait_thread
	.align 4
	.type	apara_dmem_read_word, #function
	.proc	016
apara_dmem_read_word:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g2
	sethi	%hi(16777216), %g1
	add	%g2, %g1, %g1
	mov	%g1, %o0
	call	__ajit_load_word_mmu_bypass__, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	apara_dmem_read_word, .-apara_dmem_read_word
	.align 4
	.type	apara_dma_start, #function
	.proc	020
apara_dma_start:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	st	%i3, [%fp+80]
	st	%i4, [%fp+84]
	st	%i5, [%fp+88]
	ld	[%fp+68], %o0
	mov	1, %o1
	ld	[%fp+76], %o2
	call	apara_dma_write, 0
	 nop
	ld	[%fp+68], %o0
	mov	2, %o1
	ld	[%fp+80], %o2
	call	apara_dma_write, 0
	 nop
	ld	[%fp+84], %g2
	ld	[%fp+92], %g1
	smul	%g2, %g1, %g1
	ld	[%fp+68], %o0
	mov	3, %o1
	mov	%g1, %o2
	call	apara_dma_write, 0
	 nop
	ld	[%fp+68], %o0
	mov	4, %o1
	ld	[%fp+84], %o2
	call	apara_dma_write, 0
	 nop
	ld	[%fp+68], %o0
	mov	5, %o1
	ld	[%fp+88], %o2
	call	apara_dma_write, 0
	 nop
	ld	[%fp+68], %o0
	mov	6, %o1
	ld	[%fp+92], %o2
	call	apara_dma_write, 0
	 nop
	ld	[%fp+72], %g1
	sll	%g1, 24, %g2
	ld	[%fp+96], %g1
	cmp	%g1, 0
	be	.LL45
	 nop
	mov	8, %g1
	b	.LL46
	 nop
.LL45:
	mov	0, %g1
.LL46:
	or	%g2, %g1, %g1
	or	%g1, 1, %g1
	ld	[%fp+68], %o0
	mov	0, %o1
	mov	%g1, %o2
	call	apara_dma_write, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	apara_dma_start, .-apara_dma_start
	.align 4
	.type	apara_dma_done, #function
	.proc	04
apara_dma_done:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %o0
	mov	0, %o1
	call	apara_dma_read, 0
	 nop
	mov	%o0, %g1
	and	%g1, 4, %g1
	xor	%g1, 0, %g1
	subcc	%g0, %g1, %g0
	addx	%g0, 0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	apara_dma_done, .-apara_dma_done
	.align 4
	.type	apara_dma_wait, #function
	.proc	016
apara_dma_wait:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
.LL51:
	ld	[%fp+68], %o0
	call	apara_dma_done, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	be	.LL51
	 nop
	ld	[%fp+68], %o0
	mov	0, %o1
	call	apara_dma_read, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	apara_dma_wait, .-apara_dma_wait
	.align 4
	.type	apara_dma_load, #function
	.proc	016
apara_dma_load:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	st	%i3, [%fp+80]
	ld	[%fp+80], %g1
	st	%g1, [%sp+92]
	st	%g0, [%sp+96]
	ld	[%fp+68], %o0
	mov	1, %o1
	ld	[%fp+76], %o2
	ld	[%fp+72], %o3
	mov	1, %o4
	mov	0, %o5
	call	apara_dma_start, 0
	 nop
	ld	[%fp+68], %o0
	call	apara_dma_wait, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	apara_dma_load, .-apara_dma_load
	.align 4
	.type	dword_equals, #function
	.proc	04
dword_equals:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+68], %o0
	call	apara_dmem_read_word, 0
	 nop
	mov	%o0, %g2
	ld	[%fp+72], %g1
	cmp	%g1, 0
	bge	.LL56
	 nop
	mov	-1, %g1
	b	.LL57
	 nop
.LL56:
	mov	0, %g1
.LL57:
	cmp	%g2, %g1
	bne	.LL58
	 nop
	ld	[%fp+68], %g1
	add	%g1, 4, %g1
	mov	%g1, %o0
	call	apara_dmem_read_word, 0
	 nop
	mov	%o0, %g2
	ld	[%fp+72], %g1
	cmp	%g2, %g1
	bne	.LL58
	 nop
	mov	1, %g1
	b	.LL59
	 nop
.LL58:
	mov	0, %g1
.LL59:
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	dword_equals, .-dword_equals
	.align 4
	.type	next_random, #function
	.proc	016
next_random:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	ld	[%g1], %g2
	sethi	%hi(1664000), %g1
	or	%g1, 525, %g1
	smul	%g2, %g1, %g2
	sethi	%hi(1013903360), %g1
	or	%g1, 863, %g1
	add	%g2, %g1, %g2
	ld	[%fp+68], %g1
	st	%g2, [%g1]
	ld	[%fp+68], %g1
	ld	[%g1], %g1
	srl	%g1, 8, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	next_random, .-next_random
	.section	".rodata"
	.align 4
	.type	topk_part_program, #object
	.size	topk_part_program, 1920
topk_part_program:
	.long	-1993342561
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-731971327
	.long	-402653184
	.long	-402653184
	.long	1744830464
	.long	-1801454560
	.long	277481472
	.long	276890640
	.long	1744830464
	.long	-1736374262
	.long	276956176
	.long	-1736306678
	.long	-402653184
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-2046820224
	.long	276960271
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1870396416
	.long	-1803475965
	.long	-402653184
	.long	1744830464
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1994389759
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1870527472
	.long	-1736306678
	.long	-1870524412
	.long	-402653184
	.long	-1199434750
	.long	1413546240
	.long	-402653184
	.long	1744830464
	.long	-1199430653
	.long	276954112
	.long	1744830464
	.long	1744830464
	.long	1281558530
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1870591998
	.long	-402653184
	.long	-402653184
	.long	1744830464
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1350765568
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1870388223
	.long	-1803475965
	.long	-402653184
	.long	1744830464
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1994786047
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1870529536
	.long	-402653184
	.long	-402653184
	.long	1744830464
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1870529528
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1283722240
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1283525632
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1870389247
	.long	276954128
	.long	-402653184
	.long	1744830464
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1283525632
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1870389247
	.long	948130819
	.long	1409417472
	.long	1413546240
	.long	-1602088959
	.long	-402653184
	.long	-402653184
	.long	1744830464
	.long	-335544320
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1350832131
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1801454560
	.long	277350400
	.long	277286912
	.long	1744830464
	.long	-1803468793
	.long	-402653184
	.long	-402653184
	.long	1744830464
	.long	-1994915327
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1946157056
	.long	278920224
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1870512121
	.long	276890626
	.long	-402653184
	.long	1744830464
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-402653184
	.long	478285825
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1199434750
	.long	1413546240
	.long	-402653184
	.long	1744830464
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1870249984
	.long	277166080
	.long	1744830464
	.long	1744830464
	.long	1281951746
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1803472891
	.long	-402653184
	.long	-402653184
	.long	1744830464
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1995433215
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1199426558
	.long	1413546240
	.long	-402653184
	.long	1744830464
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1281427458
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1803483127
	.long	-402653184
	.long	-402653184
	.long	1744830464
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1993865983
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1870253055
	.long	-402653184
	.long	-1199426558
	.long	1413546240
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1281427458
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1803483127
	.long	-402653184
	.long	-402653184
	.long	1744830464
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1995309823
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1199428606
	.long	1413546240
	.long	-402653184
	.long	1744830464
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1281427458
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1803483127
	.long	-402653184
	.long	-402653184
	.long	1744830464
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1994390271
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1803211775
	.long	-402653184
	.long	-1199428606
	.long	1413546240
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1281427458
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1803483127
	.long	-402653184
	.long	-402653184
	.long	1744830464
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1994785535
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1803472891
	.long	-402653184
	.long	-402653184
	.long	1744830464
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1995438335
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1199426558
	.long	1413546240
	.long	-402653184
	.long	1744830464
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1281427458
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1870395392
	.long	948055042
	.long	1413546240
	.long	1744830464
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1199426558
	.long	1413546240
	.long	1744830464
	.long	1744830464
	.long	1281558530
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1199428606
	.long	1413546240
	.long	1744830464
	.long	1744830464
	.long	1348667394
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1870253055
	.long	344271873
	.long	1744830464
	.long	1744830464
	.long	1348732930
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-402653184
	.long	-1803472891
	.long	-402653184
	.long	1744830464
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1993742591
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-402653184
	.long	-402653184
	.long	-1870577664
	.long	276965376
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-2013266208
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1361574912
	.long	1361509384
	.long	1744830464
	.long	1744830464
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1294466048
	.long	1294400520
	.long	1744830464
	.long	1744830464
	.long	-1870581760
	.long	276969472
	.long	-402653184
	.long	1744830464
	.long	-402653184
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-2013266232
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	-1946157056
	.long	278920224
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.long	1744830464
	.align 4
	.type	topk_part_dmem_image, #object
	.size	topk_part_dmem_image, 8
topk_part_dmem_image:
	.skip	8
	.local	scores
	.common	scores,256,4
	.section	".text"
	.align 4
	.global main
	.type	main, #function
	.proc	04
main:
	save	%sp, -208, %sp
	st	%g0, [%fp-32]
	mov	29, %g1
	st	%g1, [%fp-36]
	st	%g0, [%fp-28]
	b	.LL64
	 nop
.LL65:
	ld	[%fp-28], %l0
	add	%fp, -36, %g1
	mov	%g1, %o0
	call	next_random, 0
	 nop
	mov	%o0, %g1
	sethi	%hi(19456), %g2
	or	%g2, 545, %g2
	wr	%g0, 0, %y
	nop
	nop
	nop
	udiv	%g1, %g2, %g3
	sethi	%hi(19456), %g2
	or	%g2, 545, %g2
	smul	%g3, %g2, %g2
	sub	%g1, %g2, %g1
	mov	%g1, %g2
	sethi	%hi(-10240), %g1
	or	%g1, 240, %g1
	add	%g2, %g1, %g3
	sethi	%hi(scores), %g1
	or	%g1, %lo(scores), %g2
	sll	%l0, 2, %g1
	st	%g3, [%g2+%g1]
	ld	[%fp-28], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-28]
.LL64:
	ld	[%fp-28], %g1
	cmp	%g1, 63
	bleu	.LL65
	 nop
	sethi	%hi(topk_part_program), %g1
	or	%g1, %lo(topk_part_program), %o0
	mov	480, %o1
	call	apara_load_program, 0
	 nop
	sethi	%hi(scores), %g1
	or	%g1, %lo(scores), %g1
	mov	0, %o0
	mov	0, %o1
	mov	%g1, %o2
	mov	256, %o3
	call	apara_dma_load, 0
	 nop
	st	%g0, [%fp-20]
	b	.LL66
	 nop
.LL67:
	ld	[%fp-20], %g1
	mov	0, %g2
	mov	%g1, %g3
	ld	[%fp-20], %o0
	mov	1, %o1
	mov	%g2, %o2
	mov	%g3, %o3
	call	apara_write_thread_register, 0
	 nop
	sethi	%hi(8192), %g1
	or	%g1, 32, %g2
	ld	[%fp-20], %g1
	sub	%g2, %g1, %g1
	sll	%g1, 11, %g1
	ld	[%fp-20], %o0
	mov	0, %o1
	mov	%g1, %o2
	call	apara_start_c_thread, 0
	 nop
	ld	[%fp-20], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-20]
.LL66:
	ld	[%fp-20], %g1
	cmp	%g1, 3
	bleu	.LL67
	 nop
	st	%g0, [%fp-20]
	b	.LL68
	 nop
.LL86:
	ld	[%fp-20], %o0
	call	apara_wait_thread, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-16]
	sethi	%hi(-20480), %g1
	or	%g1, 480, %g1
	st	%g1, [%fp-48]
	sethi	%hi(-20480), %g1
	or	%g1, 480, %g1
	st	%g1, [%fp-44]
	sethi	%hi(-20480), %g1
	or	%g1, 480, %g1
	st	%g1, [%fp-40]
	ld	[%fp-16], %g2
	sethi	%hi(-2113929216), %g1
	xor	%g2, %g1, %g1
	subcc	%g0, %g1, %g0
	subx	%g0, -1, %g1
	st	%g1, [%fp-12]
	ld	[%fp-20], %g1
	sll	%g1, 4, %g1
	st	%g1, [%fp-28]
	b	.LL69
	 nop
.LL73:
	ld	[%fp-28], %g1
	sethi	%hi(scores), %g2
	or	%g2, %lo(scores), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-8]
	ld	[%fp-48], %g2
	ld	[%fp-8], %g1
	cmp	%g2, %g1
	bge	.LL70
	 nop
	ld	[%fp-44], %g1
	st	%g1, [%fp-40]
	ld	[%fp-48], %g1
	st	%g1, [%fp-44]
	ld	[%fp-8], %g1
	st	%g1, [%fp-48]
	b	.LL71
	 nop
.LL70:
	ld	[%fp-44], %g2
	ld	[%fp-8], %g1
	cmp	%g2, %g1
	bge	.LL72
	 nop
	ld	[%fp-44], %g1
	st	%g1, [%fp-40]
	ld	[%fp-8], %g1
	st	%g1, [%fp-44]
	b	.LL71
	 nop
.LL72:
	ld	[%fp-40], %g2
	ld	[%fp-8], %g1
	cmp	%g2, %g1
	bge	.LL71
	 nop
	ld	[%fp-8], %g1
	st	%g1, [%fp-40]
.LL71:
	ld	[%fp-28], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-28]
.LL69:
	ld	[%fp-20], %g1
	add	%g1, 1, %g1
	sll	%g1, 4, %g2
	ld	[%fp-28], %g1
	cmp	%g2, %g1
	bgu	.LL73
	 nop
	st	%g0, [%fp-28]
	b	.LL74
	 nop
.LL75:
	ld	[%fp-28], %l0
	ld	[%fp-20], %g1
	sll	%g1, 4, %g2
	ld	[%fp-28], %g1
	add	%g2, %g1, %g1
	sll	%g1, 2, %g1
	mov	%g1, %o0
	call	apara_dmem_read_word, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %g2
	sll	%l0, 2, %g1
	add	%fp, %g1, %g1
	st	%g2, [%g1-112]
	ld	[%fp-28], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-28]
.LL74:
	ld	[%fp-28], %g1
	cmp	%g1, 15
	bleu	.LL75
	 nop
	mov	1, %g1
	st	%g1, [%fp-28]
	b	.LL76
	 nop
.LL78:
	ld	[%fp-28], %g1
	sll	%g1, 2, %g1
	add	%fp, %g1, %g1
	ld	[%g1-112], %g2
	ld	[%fp-28], %g1
	add	%g1, -1, %g1
	sll	%g1, 2, %g1
	add	%fp, %g1, %g1
	ld	[%g1-112], %g1
	cmp	%g2, %g1
	ble	.LL77
	 nop
	st	%g0, [%fp-12]
.LL77:
	ld	[%fp-28], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-28]
.LL76:
	ld	[%fp-28], %g1
	cmp	%g1, 15
	bleu	.LL78
	 nop
	ld	[%fp-20], %g1
	sll	%g1, 4, %g1
	st	%g1, [%fp-28]
	b	.LL79
	 nop
.LL84:
	st	%g0, [%fp-4]
	st	%g0, [%fp-24]
	b	.LL80
	 nop
.LL82:
	ld	[%fp-24], %g1
	sll	%g1, 2, %g1
	add	%fp, %g1, %g1
	ld	[%g1-112], %g2
	ld	[%fp-28], %g1
	sethi	%hi(scores), %g3
	or	%g3, %lo(scores), %g3
	sll	%g1, 2, %g1
	ld	[%g3+%g1], %g1
	cmp	%g2, %g1
	bne	.LL81
	 nop
	mov	1, %g1
	st	%g1, [%fp-4]
.LL81:
	ld	[%fp-24], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-24]
.LL80:
	ld	[%fp-24], %g1
	cmp	%g1, 15
	bleu	.LL82
	 nop
	ld	[%fp-4], %g1
	cmp	%g1, 0
	bne	.LL83
	 nop
	st	%g0, [%fp-12]
.LL83:
	ld	[%fp-28], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-28]
.LL79:
	ld	[%fp-20], %g1
	add	%g1, 1, %g1
	sll	%g1, 4, %g2
	ld	[%fp-28], %g1
	cmp	%g2, %g1
	bgu	.LL84
	 nop
	ld	[%fp-12], %g1
	cmp	%g1, 0
	be	.LL85
	 nop
	ld	[%fp-112], %g2
	ld	[%fp-48], %g1
	cmp	%g2, %g1
	bne	.LL85
	 nop
	ld	[%fp-20], %g1
	add	%g1, 32, %g1
	sll	%g1, 3, %g2
	ld	[%fp-48], %g3
	ld	[%fp-44], %g1
	add	%g3, %g1, %g3
	ld	[%fp-40], %g1
	add	%g3, %g1, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	dword_equals, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	be	.LL85
	 nop
	ld	[%fp-20], %g1
	mov	1, %g2
	sll	%g2, %g1, %g1
	ld	[%fp-32], %g2
	or	%g2, %g1, %g1
	st	%g1, [%fp-32]
.LL85:
	ld	[%fp-20], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-20]
.LL68:
	ld	[%fp-20], %g1
	cmp	%g1, 3
	bleu	.LL86
	 nop
	ld	[%fp-32], %g1
	or	%g1, 16, %g1
	st	%g1, [%fp-32]
	ld	[%fp-32], %o0
	mov	5, %o1
	call	report_and_halt, 0
	 nop
	mov	0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	main, .-main
	.ident	"GCC: (GNU) 4.4.3"
