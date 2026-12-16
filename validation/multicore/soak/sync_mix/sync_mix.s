	.file	"sync_mix.c"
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
	.type	__ajit_read_core_thread_id_word__, #function
	.proc	016
__ajit_read_core_thread_id_word__:
	save	%sp, -104, %sp
! 66 "/media/nehak/work/1_Research/SparcV8_model.git/compiler/include/ajit_access_routines.h" 1
	rd %asr29, %g1
! 0 "" 2
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	__ajit_read_core_thread_id_word__, .-__ajit_read_core_thread_id_word__
	.align 4
	.type	ajit_get_core_and_thread_id, #function
	.proc	020
ajit_get_core_and_thread_id:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	call	__ajit_read_core_thread_id_word__, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	srl	%g1, 8, %g1
	mov	%g1, %g2
	ld	[%fp+68], %g1
	stb	%g2, [%g1]
	ld	[%fp-4], %g1
	mov	%g1, %g2
	ld	[%fp+72], %g1
	stb	%g2, [%g1]
	restore
	jmp	%o7+8
	 nop
	.size	ajit_get_core_and_thread_id, .-ajit_get_core_and_thread_id
	.align 4
	.type	this_core_id, #function
	.proc	016
this_core_id:
	save	%sp, -104, %sp
	add	%fp, -1, %g2
	add	%fp, -2, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	ajit_get_core_and_thread_id, 0
	 nop
	ldub	[%fp-1], %g1
	and	%g1, 0xff, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	this_core_id, .-this_core_id
	.align 4
	.type	read_shared, #function
	.proc	016
read_shared:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	mov	%g1, %o0
	call	__ajit_load_word_mmu_bypass__, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	read_shared, .-read_shared
	.align 4
	.type	read_shared_byte, #function
	.proc	014
read_shared_byte:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
! 38 "/media/nehak/work/1_Research/SparcV8_model.git/compiler/sparc_common_routines/multicore_core.h" 1
	lduba [%g1] 0x20, %g1
! 0 "" 2
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	read_shared_byte, .-read_shared_byte
	.align 4
	.type	ajitInterruptControlRegisterAddress, #function
	.proc	016
ajitInterruptControlRegisterAddress:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+68], %g1
	add	%g1, %g1, %g1
	mov	%g1, %g2
	ld	[%fp+72], %g1
	add	%g2, %g1, %g1
	mov	%g1, %g2
	sethi	%hi(1073728512), %g1
	add	%g2, %g1, %g1
	sll	%g1, 2, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	ajitInterruptControlRegisterAddress, .-ajitInterruptControlRegisterAddress
	.align 4
	.type	readInterruptControlRegister, #function
	.proc	016
readInterruptControlRegister:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+68], %o0
	ld	[%fp+72], %o1
	call	ajitInterruptControlRegisterAddress, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %o0
	call	__ajit_load_word_mmu_bypass__, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	readInterruptControlRegister, .-readInterruptControlRegister
	.align 4
	.type	writeInterruptControlRegister, #function
	.proc	020
writeInterruptControlRegister:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	ld	[%fp+68], %o0
	ld	[%fp+72], %o1
	call	ajitInterruptControlRegisterAddress, 0
	 nop
	mov	%o0, %g1
	ld	[%fp+76], %o0
	mov	%g1, %o1
	call	__ajit_store_word_mmu_bypass__, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	writeInterruptControlRegister, .-writeInterruptControlRegister
	.align 4
	.type	ajitInterruptControlWritableBits, #function
	.proc	016
ajitInterruptControlWritableBits:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g2
	sethi	%hi(64512), %g1
	or	%g1, 1023, %g1
	and	%g2, %g1, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	ajitInterruptControlWritableBits, .-ajitInterruptControlWritableBits
	.align 4
	.type	enableInterruptController, #function
	.proc	020
enableInterruptController:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+68], %o0
	ld	[%fp+72], %o1
	call	readInterruptControlRegister, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %o0
	call	ajitInterruptControlWritableBits, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	or	%g1, 1, %g1
	ld	[%fp+68], %o0
	ld	[%fp+72], %o1
	mov	%g1, %o2
	call	writeInterruptControlRegister, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	enableInterruptController, .-enableInterruptController
	.align 4
	.type	disableInterruptController, #function
	.proc	020
disableInterruptController:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+68], %o0
	ld	[%fp+72], %o1
	call	readInterruptControlRegister, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %o0
	call	ajitInterruptControlWritableBits, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	and	%g1, -2, %g1
	ld	[%fp+68], %o0
	ld	[%fp+72], %o1
	mov	%g1, %o2
	call	writeInterruptControlRegister, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	disableInterruptController, .-disableInterruptController
	.common	ajit_global_interrupt_handlers,64,4
	.align 4
	.global ajit_initialize_interrupt_handlers_to_null
	.type	ajit_initialize_interrupt_handlers_to_null, #function
	.proc	020
ajit_initialize_interrupt_handlers_to_null:
	save	%sp, -104, %sp
	st	%g0, [%fp-4]
	b	.LL28
	 nop
.LL29:
	ld	[%fp-4], %g1
	sethi	%hi(ajit_global_interrupt_handlers), %g2
	or	%g2, %lo(ajit_global_interrupt_handlers), %g2
	sll	%g1, 2, %g1
	st	%g0, [%g2+%g1]
	ld	[%fp-4], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-4]
.LL28:
	ld	[%fp-4], %g1
	cmp	%g1, 15
	ble	.LL29
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	ajit_initialize_interrupt_handlers_to_null, .-ajit_initialize_interrupt_handlers_to_null
	.align 4
	.global ajit_set_interrupt_handler
	.type	ajit_set_interrupt_handler, #function
	.proc	020
ajit_set_interrupt_handler:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+68], %g1
	cmp	%g1, 15
	bgu	.LL33
	 nop
	ld	[%fp+68], %g1
	sethi	%hi(ajit_global_interrupt_handlers), %g2
	or	%g2, %lo(ajit_global_interrupt_handlers), %g2
	sll	%g1, 2, %g1
	ld	[%fp+72], %g3
	st	%g3, [%g2+%g1]
.LL33:
	restore
	jmp	%o7+8
	 nop
	.size	ajit_set_interrupt_handler, .-ajit_set_interrupt_handler
	.align 4
	.global ajit_generic_interrupt_handler
	.type	ajit_generic_interrupt_handler, #function
	.proc	020
ajit_generic_interrupt_handler:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -13, %g2
	add	%fp, -14, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	ajit_get_core_and_thread_id, 0
	 nop
	ldub	[%fp-13], %g1
	and	%g1, 0xff, %g2
	ldub	[%fp-14], %g1
	and	%g1, 0xff, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	disableInterruptController, 0
	 nop
	mov	1, %g1
	st	%g1, [%fp-12]
	ld	[%fp+68], %g1
	srl	%g1, 4, %g1
	and	%g1, 255, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, 16
	bleu	.LL35
	 nop
	ld	[%fp-8], %g1
	cmp	%g1, 31
	bgu	.LL35
	 nop
	ld	[%fp-8], %g1
	add	%g1, -16, %g1
	sethi	%hi(ajit_global_interrupt_handlers), %g2
	or	%g2, %lo(ajit_global_interrupt_handlers), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	cmp	%g1, 0
	be	.LL35
	 nop
	ld	[%fp-4], %g1
	call	%g1, 0
	 nop
	st	%g0, [%fp-12]
.LL35:
	ldub	[%fp-13], %g1
	and	%g1, 0xff, %g2
	ldub	[%fp-14], %g1
	and	%g1, 0xff, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	enableInterruptController, 0
	 nop
	ld	[%fp-12], %g1
	cmp	%g1, 0
	be	.LL37
	 nop
! 149 "/media/nehak/work/1_Research/SparcV8_model.git/compiler/include/ajit_mt_irc.h" 1
	ta 0
! 0 "" 2
.LL37:
	restore
	jmp	%o7+8
	 nop
	.size	ajit_generic_interrupt_handler, .-ajit_generic_interrupt_handler
	.align 4
	.type	report_and_halt, #function
	.proc	020
report_and_halt:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+72], %g1
	cmp	%g1, 31
	bgu	.LL39
	 nop
	ld	[%fp+72], %g1
	mov	1, %g2
	sll	%g2, %g1, %g1
	add	%g1, -1, %g1
	b	.LL40
	 nop
.LL39:
	mov	-1, %g1
.LL40:
	st	%g1, [%fp-8]
	ld	[%fp+68], %g2
	ld	[%fp-8], %g1
	xor	%g2, %g1, %g1
	subcc	%g0, %g1, %g0
	subx	%g0, -1, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	ld	[%fp+68], %g2
! 62 "validation/multicore/soak/sync_mix/../../multicore_common.h" 1
	mov %g1, %o0
	mov %g2, %o1
	ta 0
! 0 "" 2
.LL41:
	b	.LL41
	 nop
	.size	report_and_halt, .-report_and_halt
	.align 4
	.type	atomic_ldstub, #function
	.proc	014
atomic_ldstub:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
! 44 "/media/nehak/work/1_Research/SparcV8_model.git/compiler/sparc_common_routines/multicore_sync.h" 1
	ldstub [%g1], %g1
! 0 "" 2
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	atomic_ldstub, .-atomic_ldstub
	.align 4
	.type	atomic_swap, #function
	.proc	016
atomic_swap:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+68], %g2
	ld	[%fp+72], %g1
! 52 "/media/nehak/work/1_Research/SparcV8_model.git/compiler/sparc_common_routines/multicore_sync.h" 1
	swap [%g2], %g1
! 0 "" 2
	st	%g1, [%fp+72]
	ld	[%fp+72], %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	atomic_swap, .-atomic_swap
	.align 4
	.type	memory_fence, #function
	.proc	020
memory_fence:
	save	%sp, -96, %sp
! 61 "/media/nehak/work/1_Research/SparcV8_model.git/compiler/sparc_common_routines/multicore_sync.h" 1
	stbar
! 0 "" 2
	restore
	jmp	%o7+8
	 nop
	.size	memory_fence, .-memory_fence
	.align 4
	.type	acquire_mutex_using_ldstub, #function
	.proc	020
acquire_mutex_using_ldstub:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	st	%g1, [%fp-4]
	b	.LL50
	 nop
.LL51:
	ld	[%fp-4], %o0
	call	read_shared_byte, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL51
	 nop
.LL50:
	ld	[%fp-4], %o0
	call	atomic_ldstub, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL51
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	acquire_mutex_using_ldstub, .-acquire_mutex_using_ldstub
	.align 4
	.type	release_mutex_using_ldstub, #function
	.proc	020
release_mutex_using_ldstub:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	call	memory_fence, 0
	 nop
	ld	[%fp+68], %g1
	stb	%g0, [%g1]
	restore
	jmp	%o7+8
	 nop
	.size	release_mutex_using_ldstub, .-release_mutex_using_ldstub
	.align 4
	.type	acquire_mutex_using_swap, #function
	.proc	020
acquire_mutex_using_swap:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	st	%g1, [%fp-4]
	b	.LL56
	 nop
.LL57:
	ld	[%fp-4], %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL57
	 nop
.LL56:
	ld	[%fp-4], %o0
	mov	1, %o1
	call	atomic_swap, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL57
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	acquire_mutex_using_swap, .-acquire_mutex_using_swap
	.align 4
	.type	release_mutex_using_swap, #function
	.proc	020
release_mutex_using_swap:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	call	memory_fence, 0
	 nop
	ld	[%fp+68], %g1
	st	%g0, [%g1]
	restore
	jmp	%o7+8
	 nop
	.size	release_mutex_using_swap, .-release_mutex_using_swap
	.align 4
	.type	atomic_fetch_and_add, #function
	.proc	016
atomic_fetch_and_add:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+68], %g1
	mov	%g1, %o0
	call	acquire_mutex_using_ldstub, 0
	 nop
	ld	[%fp+68], %g1
	add	%g1, 4, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g2
	ld	[%fp+72], %g1
	add	%g2, %g1, %g2
	ld	[%fp+68], %g1
	st	%g2, [%g1+4]
	ld	[%fp+68], %g1
	mov	%g1, %o0
	call	release_mutex_using_ldstub, 0
	 nop
	ld	[%fp-4], %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	atomic_fetch_and_add, .-atomic_fetch_and_add
	.align 4
	.type	atomic_counter_read, #function
	.proc	016
atomic_counter_read:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	add	%g1, 4, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	atomic_counter_read, .-atomic_counter_read
	.align 4
	.type	ticket_lock_acquire, #function
	.proc	016
ticket_lock_acquire:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	mov	%g1, %o0
	mov	1, %o1
	call	atomic_fetch_and_add, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
.LL66:
	ld	[%fp+68], %g1
	add	%g1, 8, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g2
	ld	[%fp-4], %g1
	cmp	%g2, %g1
	bne	.LL66
	 nop
	ld	[%fp-4], %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	ticket_lock_acquire, .-ticket_lock_acquire
	.align 4
	.type	ticket_lock_release, #function
	.proc	020
ticket_lock_release:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	call	memory_fence, 0
	 nop
	ld	[%fp+68], %g1
	add	%g1, 8, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	add	%g1, 1, %g2
	ld	[%fp+68], %g1
	st	%g2, [%g1+8]
	restore
	jmp	%o7+8
	 nop
	.size	ticket_lock_release, .-ticket_lock_release
	.align 4
	.type	barrier_wait, #function
	.proc	020
barrier_wait:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	call	this_core_id, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	ld	[%fp+68], %g2
	add	%g1, 2, %g1
	sll	%g1, 2, %g1
	add	%g2, %g1, %g1
	ld	[%g1+4], %g1
	xor	%g1, 0, %g1
	subcc	%g0, %g1, %g0
	subx	%g0, -1, %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp+68], %g2
	add	%g1, 2, %g1
	sll	%g1, 2, %g1
	add	%g2, %g1, %g1
	ld	[%fp-4], %g2
	st	%g2, [%g1+4]
	ld	[%fp+68], %g1
	mov	%g1, %o0
	mov	1, %o1
	call	atomic_fetch_and_add, 0
	 nop
	mov	%o0, %g2
	ld	[%fp+72], %g1
	add	%g1, -1, %g1
	cmp	%g2, %g1
	bne	.LL71
	 nop
	ld	[%fp+68], %g1
	st	%g0, [%g1+4]
	call	memory_fence, 0
	 nop
	ld	[%fp+68], %g1
	ld	[%fp-4], %g2
	st	%g2, [%g1+8]
	b	.LL73
	 nop
.LL71:
	ld	[%fp+68], %g1
	add	%g1, 8, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g2
	ld	[%fp-4], %g1
	cmp	%g2, %g1
	bne	.LL71
	 nop
.LL73:
	restore
	jmp	%o7+8
	 nop
	.size	barrier_wait, .-barrier_wait
	.align 4
	.type	semaphore_try_wait, #function
	.proc	04
semaphore_try_wait:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%g0, [%fp-8]
	ld	[%fp+68], %g1
	mov	%g1, %o0
	call	acquire_mutex_using_ldstub, 0
	 nop
	ld	[%fp+68], %g1
	add	%g1, 4, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	cmp	%g1, 0
	be	.LL75
	 nop
	ld	[%fp-4], %g1
	add	%g1, -1, %g2
	ld	[%fp+68], %g1
	st	%g2, [%g1+4]
	mov	1, %g1
	st	%g1, [%fp-8]
.LL75:
	ld	[%fp+68], %g1
	mov	%g1, %o0
	call	release_mutex_using_ldstub, 0
	 nop
	ld	[%fp-8], %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	semaphore_try_wait, .-semaphore_try_wait
	.align 4
	.type	semaphore_wait, #function
	.proc	020
semaphore_wait:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	b	.LL78
	 nop
.LL79:
	ld	[%fp+68], %g1
	add	%g1, 4, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	be	.LL79
	 nop
.LL78:
	ld	[%fp+68], %o0
	call	semaphore_try_wait, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	be	.LL79
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	semaphore_wait, .-semaphore_wait
	.align 4
	.type	semaphore_post, #function
	.proc	020
semaphore_post:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	mov	%g1, %o0
	call	acquire_mutex_using_ldstub, 0
	 nop
	ld	[%fp+68], %g1
	add	%g1, 4, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	add	%g1, 1, %g2
	ld	[%fp+68], %g1
	st	%g2, [%g1+4]
	ld	[%fp+68], %g1
	mov	%g1, %o0
	call	release_mutex_using_ldstub, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	semaphore_post, .-semaphore_post
	.align 4
	.type	ajitIpiDestinationBit, #function
	.proc	016
ajitIpiDestinationBit:
	save	%sp, -96, %sp
	mov	%i0, %g2
	mov	%i1, %g1
	stb	%g2, [%fp+68]
	stb	%g1, [%fp+72]
	ldub	[%fp+68], %g1
	and	%g1, 0xff, %g1
	add	%g1, %g1, %g1
	mov	%g1, %g2
	ldub	[%fp+72], %g1
	and	%g1, 0xff, %g1
	add	%g2, %g1, %g1
	mov	1, %g2
	sll	%g2, %g1, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	ajitIpiDestinationBit, .-ajitIpiDestinationBit
	.align 4
	.type	ajitIpiMessageAddress, #function
	.proc	016
ajitIpiMessageAddress:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	mov	%i1, %g2
	mov	%i2, %g1
	stb	%g2, [%fp+72]
	stb	%g1, [%fp+76]
	ldub	[%fp+72], %g1
	and	%g1, 0xff, %g1
	add	%g1, %g1, %g1
	mov	%g1, %g2
	ldub	[%fp+76], %g1
	and	%g1, 0xff, %g1
	add	%g2, %g1, %g1
	sll	%g1, 3, %g1
	mov	%g1, %g2
	ld	[%fp+68], %g1
	add	%g2, %g1, %g1
	add	%g1, 8, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	ajitIpiMessageAddress, .-ajitIpiMessageAddress
	.align 4
	.type	__ajit_set_ipi_interrupt__, #function
	.proc	04
__ajit_set_ipi_interrupt__:
	save	%sp, -120, %sp
	st	%i0, [%fp+68]
	mov	%i1, %g4
	mov	%i2, %g3
	mov	%i3, %g2
	mov	%i4, %g1
	st	%i5, [%fp+88]
	stb	%g4, [%fp+72]
	stb	%g3, [%fp+76]
	stb	%g2, [%fp+80]
	stb	%g1, [%fp+84]
	ldub	[%fp+80], %g1
	and	%g1, 0xff, %g2
	ldub	[%fp+84], %g1
	and	%g1, 0xff, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	ajitIpiDestinationBit, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-20]
	ld	[%fp+68], %o0
	call	__ajit_load_word_mmu_bypass__, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-16]
	ld	[%fp+68], %g1
	add	%g1, 4, %g1
	mov	%g1, %o0
	call	__ajit_load_word_mmu_bypass__, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-12]
	ld	[%fp-12], %g2
	ld	[%fp-16], %g1
	and	%g2, %g1, %g2
	ld	[%fp-20], %g1
	and	%g2, %g1, %g1
	cmp	%g1, 0
	be	.LL88
	 nop
	mov	1, %g1
	b	.LL89
	 nop
.LL88:
	ldub	[%fp+80], %g1
	and	%g1, 0xff, %g2
	ldub	[%fp+84], %g1
	and	%g1, 0xff, %g1
	ld	[%fp+68], %o0
	mov	%g2, %o1
	mov	%g1, %o2
	call	ajitIpiMessageAddress, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-8]
	ldub	[%fp+72], %g1
	and	%g1, 0xff, %g1
	sll	%g1, 24, %g2
	ldub	[%fp+76], %g1
	and	%g1, 0xff, %g1
	sll	%g1, 16, %g1
	or	%g2, %g1, %g2
	ldub	[%fp+80], %g1
	and	%g1, 0xff, %g1
	sll	%g1, 8, %g1
	or	%g2, %g1, %g2
	ldub	[%fp+84], %g1
	and	%g1, 0xff, %g1
	or	%g2, %g1, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %o0
	ld	[%fp-8], %o1
	call	__ajit_store_word_mmu_bypass__, 0
	 nop
	ld	[%fp+88], %g2
	ld	[%fp-8], %g1
	add	%g1, 4, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	__ajit_store_word_mmu_bypass__, 0
	 nop
	ld	[%fp-12], %g2
	ld	[%fp-20], %g1
	or	%g2, %g1, %g2
	ld	[%fp+68], %g1
	add	%g1, 4, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	__ajit_store_word_mmu_bypass__, 0
	 nop
	mov	0, %g1
.LL89:
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	__ajit_set_ipi_interrupt__, .-__ajit_set_ipi_interrupt__
	.align 4
	.type	__ajit_clear_ipi_interrupt__, #function
	.proc	04
__ajit_clear_ipi_interrupt__:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	mov	%i1, %g2
	mov	%i2, %g1
	stb	%g2, [%fp+72]
	stb	%g1, [%fp+76]
	ldub	[%fp+72], %g1
	and	%g1, 0xff, %g2
	ldub	[%fp+76], %g1
	and	%g1, 0xff, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	ajitIpiDestinationBit, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-12]
	ld	[%fp+68], %o0
	call	__ajit_load_word_mmu_bypass__, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-8]
	ld	[%fp+68], %g1
	add	%g1, 4, %g1
	mov	%g1, %o0
	call	__ajit_load_word_mmu_bypass__, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-12], %g1
	xnor	%g0, %g1, %g2
	ld	[%fp-4], %g1
	and	%g2, %g1, %g2
	ld	[%fp+68], %g1
	add	%g1, 4, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	__ajit_store_word_mmu_bypass__, 0
	 nop
	ld	[%fp-8], %g2
	ld	[%fp-12], %g1
	and	%g2, %g1, %g1
	xor	%g1, 0, %g1
	subcc	%g0, %g1, %g0
	subx	%g0, -1, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	__ajit_clear_ipi_interrupt__, .-__ajit_clear_ipi_interrupt__
	.align 4
	.type	__ajit_enable_ipi_interrupt__, #function
	.proc	04
__ajit_enable_ipi_interrupt__:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	mov	%i1, %g2
	mov	%i2, %g1
	stb	%g2, [%fp+72]
	stb	%g1, [%fp+76]
	ldub	[%fp+72], %g1
	and	%g1, 0xff, %g2
	ldub	[%fp+76], %g1
	and	%g1, 0xff, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	ajitIpiDestinationBit, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-8]
	ld	[%fp+68], %o0
	call	__ajit_load_word_mmu_bypass__, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g2
	ld	[%fp-8], %g1
	and	%g2, %g1, %g1
	cmp	%g1, 0
	be	.LL94
	 nop
	mov	1, %g1
	b	.LL95
	 nop
.LL94:
	ld	[%fp-4], %g2
	ld	[%fp-8], %g1
	or	%g2, %g1, %g1
	mov	%g1, %o0
	ld	[%fp+68], %o1
	call	__ajit_store_word_mmu_bypass__, 0
	 nop
	mov	0, %g1
.LL95:
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	__ajit_enable_ipi_interrupt__, .-__ajit_enable_ipi_interrupt__
	.align 4
	.type	interrupts_off, #function
	.proc	016
interrupts_off:
	save	%sp, -104, %sp
	mov	3840, %g3
! 35 "/media/nehak/work/1_Research/SparcV8_model.git/compiler/sparc_common_routines/multicore_platform.h" 1
	rd %psr, %g2
	or %g2, %g3, %g1
	wr %g1, %psr
	nop
	nop
	nop
! 0 "" 2
	st	%g2, [%fp-8]
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	and	%g1, 3840, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	interrupts_off, .-interrupts_off
	.align 4
	.type	interrupts_restore, #function
	.proc	020
interrupts_restore:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g2
	mov	3840, %g3
! 50 "/media/nehak/work/1_Research/SparcV8_model.git/compiler/sparc_common_routines/multicore_platform.h" 1
	rd %psr, %g1
	andn %g1, %g3, %g1
	or %g1, %g2, %g1
	wr %g1, %psr
	nop
	nop
	nop
! 0 "" 2
	st	%g1, [%fp-4]
	restore
	jmp	%o7+8
	 nop
	.size	interrupts_restore, .-interrupts_restore
	.align 4
	.type	platform_lock, #function
	.proc	016
platform_lock:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	call	interrupts_off, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp+68], %g1
	mov	%g1, %o0
	call	acquire_mutex_using_ldstub, 0
	 nop
	ld	[%fp-4], %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	platform_lock, .-platform_lock
	.align 4
	.type	platform_unlock, #function
	.proc	020
platform_unlock:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+68], %g1
	mov	%g1, %o0
	call	release_mutex_using_ldstub, 0
	 nop
	ld	[%fp+72], %o0
	call	interrupts_restore, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	platform_unlock, .-platform_unlock
	.local	console_lock
	.common	console_lock,1,1
	.local	ipi_lock
	.common	ipi_lock,1,1
	.align 4
	.type	ipi_start_on_this_core, #function
	.proc	020
ipi_start_on_this_core:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	call	this_core_id, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-8]
	sethi	%hi(ipi_lock), %g1
	or	%g1, %lo(ipi_lock), %o0
	call	platform_lock, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	mov	11, %o0
	ld	[%fp+68], %o1
	call	ajit_set_interrupt_handler, 0
	 nop
	ld	[%fp-8], %g1
	and	%g1, 0xff, %g1
	sethi	%hi(-53248), %g2
	or	%g2, 128, %o0
	mov	%g1, %o1
	mov	0, %o2
	call	__ajit_enable_ipi_interrupt__, 0
	 nop
	sethi	%hi(ipi_lock), %g1
	or	%g1, %lo(ipi_lock), %o0
	ld	[%fp-4], %o1
	call	platform_unlock, 0
	 nop
	ld	[%fp-8], %l0
	ld	[%fp-8], %g1
	mov	%g1, %o0
	mov	0, %o1
	call	readInterruptControlRegister, 0
	 nop
	mov	%o0, %g1
	or	%g1, 2049, %g1
	mov	%l0, %o0
	mov	0, %o1
	mov	%g1, %o2
	call	writeInterruptControlRegister, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	ipi_start_on_this_core, .-ipi_start_on_this_core
	.align 4
	.type	ipi_try_send, #function
	.proc	04
ipi_try_send:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	sethi	%hi(ipi_lock), %g1
	or	%g1, %lo(ipi_lock), %o0
	call	platform_lock, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-8]
	call	this_core_id, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g2
	ld	[%fp+68], %g1
	and	%g1, 0xff, %g1
	sethi	%hi(-53248), %g3
	or	%g3, 128, %o0
	mov	%g2, %o1
	mov	0, %o2
	mov	%g1, %o3
	mov	0, %o4
	ld	[%fp+72], %o5
	call	__ajit_set_ipi_interrupt__, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	sethi	%hi(ipi_lock), %g1
	or	%g1, %lo(ipi_lock), %o0
	ld	[%fp-8], %o1
	call	platform_unlock, 0
	 nop
	ld	[%fp-4], %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	ipi_try_send, .-ipi_try_send
	.align 4
	.type	ipi_pending, #function
	.proc	04
ipi_pending:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	sethi	%hi(-53248), %g1
	or	%g1, 128, %o0
	call	__ajit_load_word_mmu_bypass__, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-8]
	sethi	%hi(-53248), %g1
	or	%g1, 132, %o0
	call	__ajit_load_word_mmu_bypass__, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g2
	ld	[%fp-4], %g1
	and	%g2, %g1, %l0
	ld	[%fp+68], %g1
	and	%g1, 0xff, %g1
	mov	%g1, %o0
	mov	0, %o1
	call	ajitIpiDestinationBit, 0
	 nop
	mov	%o0, %g1
	and	%l0, %g1, %g1
	xor	%g1, 0, %g1
	subcc	%g0, %g1, %g0
	addx	%g0, 0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	ipi_pending, .-ipi_pending
	.align 4
	.type	ipi_send, #function
	.proc	020
ipi_send:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
.LL112:
	ld	[%fp+68], %o0
	call	ipi_pending, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL112
	 nop
	ld	[%fp+68], %o0
	ld	[%fp+72], %o1
	call	ipi_try_send, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL112
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	ipi_send, .-ipi_send
	.align 4
	.type	ipi_receive, #function
	.proc	0120
ipi_receive:
	save	%sp, -120, %sp
	st	%i0, [%fp+68]
	call	this_core_id, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-20]
	ld	[%fp-20], %g1
	and	%g1, 0xff, %g1
	sethi	%hi(-53248), %g2
	or	%g2, 128, %o0
	mov	%g1, %o1
	mov	0, %o2
	call	ajitIpiMessageAddress, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-16]
	ld	[%fp-16], %o0
	call	__ajit_load_word_mmu_bypass__, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-12]
	ld	[%fp-16], %g1
	add	%g1, 4, %g1
	mov	%g1, %o0
	call	__ajit_load_word_mmu_bypass__, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-8]
	sethi	%hi(ipi_lock), %g1
	or	%g1, %lo(ipi_lock), %o0
	call	platform_lock, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-20], %g1
	and	%g1, 0xff, %g1
	sethi	%hi(-53248), %g2
	or	%g2, 128, %o0
	mov	%g1, %o1
	mov	0, %o2
	call	__ajit_clear_ipi_interrupt__, 0
	 nop
	sethi	%hi(ipi_lock), %g1
	or	%g1, %lo(ipi_lock), %o0
	ld	[%fp-4], %o1
	call	platform_unlock, 0
	 nop
	ld	[%fp+68], %g1
	cmp	%g1, 0
	be	.LL115
	 nop
	ld	[%fp-12], %g1
	srl	%g1, 24, %g2
	ld	[%fp+68], %g1
	st	%g2, [%g1]
.LL115:
	ld	[%fp-8], %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	ipi_receive, .-ipi_receive
	.align 4
	.type	mmu_context, #function
	.proc	016
mmu_context:
	save	%sp, -104, %sp
	mov	512, %g1
! 179 "/media/nehak/work/1_Research/SparcV8_model.git/compiler/sparc_common_routines/multicore_platform.h" 1
	lda [%g1] 0x04, %g1
! 0 "" 2
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	mmu_context, .-mmu_context
	.align 4
	.type	mmu_set_context, #function
	.proc	020
mmu_set_context:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	mov	512, %g2
! 185 "/media/nehak/work/1_Research/SparcV8_model.git/compiler/sparc_common_routines/multicore_platform.h" 1
	sta %g1, [%g2] 0x04
! 0 "" 2
	restore
	jmp	%o7+8
	 nop
	.size	mmu_set_context, .-mmu_set_context
	.align 4
	.type	tlb_flush_page, #function
	.proc	020
tlb_flush_page:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	call	interrupts_off, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-8]
	call	mmu_context, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp+72], %o0
	call	mmu_set_context, 0
	 nop
	ld	[%fp+68], %g1
	and	%g1, -4096, %g1
! 200 "/media/nehak/work/1_Research/SparcV8_model.git/compiler/sparc_common_routines/multicore_platform.h" 1
	sta %g0, [%g1] 0x03
! 0 "" 2
	ld	[%fp-4], %o0
	call	mmu_set_context, 0
	 nop
	ld	[%fp-8], %o0
	call	interrupts_restore, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	tlb_flush_page, .-tlb_flush_page
	.local	shootdown_lock
	.common	shootdown_lock,1,1
	.local	shootdown_va
	.common	shootdown_va,4,4
	.local	shootdown_context
	.common	shootdown_context,4,4
	.local	shootdown_number
	.common	shootdown_number,4,4
	.local	shootdown_done
	.common	shootdown_done,16,4
	.align 4
	.type	tlb_shootdown_ipi_handler, #function
	.proc	020
tlb_shootdown_ipi_handler:
	save	%sp, -104, %sp
	mov	0, %o0
	call	ipi_receive, 0
	 nop
	sethi	%hi(shootdown_va), %g1
	or	%g1, %lo(shootdown_va), %o0
	call	read_shared, 0
	 nop
	mov	%o0, %l0
	sethi	%hi(shootdown_context), %g1
	or	%g1, %lo(shootdown_context), %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	mov	%l0, %o0
	mov	%g1, %o1
	call	tlb_flush_page, 0
	 nop
	sethi	%hi(shootdown_number), %g1
	or	%g1, %lo(shootdown_number), %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	call	this_core_id, 0
	 nop
	mov	%o0, %g1
	sll	%g1, 2, %g2
	sethi	%hi(shootdown_done), %g1
	or	%g1, %lo(shootdown_done), %g1
	add	%g2, %g1, %g1
	ld	[%fp-4], %o0
	mov	%g1, %o1
	call	__ajit_store_word_mmu_bypass__, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	tlb_shootdown_ipi_handler, .-tlb_shootdown_ipi_handler
	.local	ldstub_lock
	.common	ldstub_lock,1,1
	.local	swap_lock
	.common	swap_lock,4,4
	.local	ticket
	.common	ticket,12,4
	.local	fetch_counter
	.common	fetch_counter,8,4
	.local	semaphore
	.common	semaphore,8,4
	.local	barrier
	.common	barrier,28,4
	.local	counter
	.common	counter,4,4
	.local	inside
	.common	inside,4,4
	.local	most_inside
	.common	most_inside,4,4
	.local	inside_lock
	.common	inside_lock,1,1
	.local	arrivals
	.common	arrivals,4,4
	.local	values_seen
	.common	values_seen,320,4
	.local	ipis_taken
	.common	ipis_taken,16,4
	.local	ipis_wrong
	.common	ipis_wrong,16,4
	.align 4
	.type	sync_cores, #function
	.proc	020
sync_cores:
	save	%sp, -96, %sp
	sethi	%hi(barrier), %g1
	or	%g1, %lo(barrier), %o0
	mov	4, %o1
	call	barrier_wait, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	sync_cores, .-sync_cores
	.align 4
	.type	next_random, #function
	.proc	016
next_random:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	sll	%g1, 13, %g1
	ld	[%fp+68], %g2
	xor	%g2, %g1, %g1
	st	%g1, [%fp+68]
	ld	[%fp+68], %g1
	srl	%g1, 17, %g1
	ld	[%fp+68], %g2
	xor	%g2, %g1, %g1
	st	%g1, [%fp+68]
	ld	[%fp+68], %g1
	sll	%g1, 5, %g1
	ld	[%fp+68], %g2
	xor	%g2, %g1, %g1
	st	%g1, [%fp+68]
	ld	[%fp+68], %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	next_random, .-next_random
	.align 4
	.type	delay, #function
	.proc	020
delay:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	srl	%g1, 11, %g2
	ld	[%fp+68], %g1
	xor	%g2, %g1, %l0
	call	this_core_id, 0
	 nop
	mov	%o0, %g1
	add	%g1, 1, %g1
	smul	%l0, %g1, %g1
	and	%g1, 63, %g1
	st	%g1, [%fp-4]
	b	.LL130
	 nop
.LL131:
	ld	[%fp-4], %g1
	add	%g1, -1, %g1
	st	%g1, [%fp-4]
.LL130:
	ld	[%fp-4], %g1
	cmp	%g1, 0
	bne	.LL131
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	delay, .-delay
	.align 4
	.type	ipi_handler, #function
	.proc	020
ipi_handler:
	save	%sp, -112, %sp
	call	this_core_id, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-8]
	add	%fp, -12, %g1
	mov	%g1, %o0
	call	ipi_receive, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-12], %g1
	ld	[%fp-4], %g2
	cmp	%g2, %g1
	be	.LL134
	 nop
	ld	[%fp-8], %l0
	ld	[%fp-8], %g1
	sll	%g1, 2, %g2
	sethi	%hi(ipis_wrong), %g1
	or	%g1, %lo(ipis_wrong), %g1
	add	%g2, %g1, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	add	%g1, 1, %g3
	sethi	%hi(ipis_wrong), %g1
	or	%g1, %lo(ipis_wrong), %g2
	sll	%l0, 2, %g1
	st	%g3, [%g2+%g1]
.LL134:
	ld	[%fp-8], %l0
	ld	[%fp-8], %g1
	sll	%g1, 2, %g2
	sethi	%hi(ipis_taken), %g1
	or	%g1, %lo(ipis_taken), %g1
	add	%g2, %g1, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	add	%g1, 1, %g3
	sethi	%hi(ipis_taken), %g1
	or	%g1, %lo(ipis_taken), %g2
	sll	%l0, 2, %g1
	st	%g3, [%g2+%g1]
	restore
	jmp	%o7+8
	 nop
	.size	ipi_handler, .-ipi_handler
	.align 4
	.type	run_round, #function
	.proc	04
run_round:
	save	%sp, -128, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	call	this_core_id, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-28]
	mov	1, %g1
	st	%g1, [%fp-20]
	ld	[%fp+68], %g1
	cmp	%g1, 5
	bgu	.LL137
	 nop
	ld	[%fp+68], %g1
	sll	%g1, 2, %g2
	sethi	%hi(.LL144), %g1
	or	%g1, %lo(.LL144), %g1
	ld	[%g2+%g1], %g1
	jmp	%g1
	 nop
	.section	".rodata"
	.section	".text"
.LL138:
	ld	[%fp-28], %g1
	cmp	%g1, 0
	bne	.LL145
	 nop
	sethi	%hi(counter), %g1
	or	%g1, %lo(counter), %g1
	st	%g0, [%g1]
.LL145:
	call	sync_cores, 0
	 nop
	st	%g0, [%fp-24]
	b	.LL146
	 nop
.LL147:
	ld	[%fp+76], %g2
	ld	[%fp-24], %g1
	add	%g2, %g1, %g1
	mov	%g1, %o0
	call	delay, 0
	 nop
	sethi	%hi(ldstub_lock), %g1
	or	%g1, %lo(ldstub_lock), %g1
	mov	%g1, %o0
	call	acquire_mutex_using_ldstub, 0
	 nop
	sethi	%hi(counter), %g1
	or	%g1, %lo(counter), %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	add	%g1, 1, %g2
	sethi	%hi(counter), %g1
	or	%g1, %lo(counter), %g1
	st	%g2, [%g1]
	sethi	%hi(ldstub_lock), %g1
	or	%g1, %lo(ldstub_lock), %g1
	mov	%g1, %o0
	call	release_mutex_using_ldstub, 0
	 nop
	ld	[%fp-24], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-24]
.LL146:
	ld	[%fp-24], %g2
	ld	[%fp+72], %g1
	cmp	%g2, %g1
	blu	.LL147
	 nop
	call	sync_cores, 0
	 nop
	sethi	%hi(counter), %g1
	or	%g1, %lo(counter), %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g2
	ld	[%fp+72], %g1
	sll	%g1, 2, %g1
	xor	%g2, %g1, %g1
	subcc	%g0, %g1, %g0
	subx	%g0, -1, %g1
	b	.LL148
	 nop
.LL139:
	ld	[%fp-28], %g1
	cmp	%g1, 0
	bne	.LL149
	 nop
	sethi	%hi(counter), %g1
	or	%g1, %lo(counter), %g1
	st	%g0, [%g1]
.LL149:
	call	sync_cores, 0
	 nop
	st	%g0, [%fp-24]
	b	.LL150
	 nop
.LL151:
	ld	[%fp+76], %g2
	ld	[%fp-24], %g1
	add	%g2, %g1, %g1
	mov	%g1, %o0
	call	delay, 0
	 nop
	sethi	%hi(swap_lock), %g1
	or	%g1, %lo(swap_lock), %g1
	mov	%g1, %o0
	call	acquire_mutex_using_swap, 0
	 nop
	sethi	%hi(counter), %g1
	or	%g1, %lo(counter), %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	add	%g1, 1, %g2
	sethi	%hi(counter), %g1
	or	%g1, %lo(counter), %g1
	st	%g2, [%g1]
	sethi	%hi(swap_lock), %g1
	or	%g1, %lo(swap_lock), %g1
	mov	%g1, %o0
	call	release_mutex_using_swap, 0
	 nop
	ld	[%fp-24], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-24]
.LL150:
	ld	[%fp-24], %g2
	ld	[%fp+72], %g1
	cmp	%g2, %g1
	blu	.LL151
	 nop
	call	sync_cores, 0
	 nop
	sethi	%hi(counter), %g1
	or	%g1, %lo(counter), %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g2
	ld	[%fp+72], %g1
	sll	%g1, 2, %g1
	xor	%g2, %g1, %g1
	subcc	%g0, %g1, %g0
	subx	%g0, -1, %g1
	b	.LL148
	 nop
.LL140:
	ld	[%fp-28], %g1
	cmp	%g1, 0
	bne	.LL152
	 nop
	sethi	%hi(counter), %g1
	or	%g1, %lo(counter), %g1
	st	%g0, [%g1]
.LL152:
	call	sync_cores, 0
	 nop
	st	%g0, [%fp-24]
	b	.LL153
	 nop
.LL154:
	ld	[%fp+76], %g2
	ld	[%fp-24], %g1
	add	%g2, %g1, %g1
	mov	%g1, %o0
	call	delay, 0
	 nop
	sethi	%hi(ticket), %g1
	or	%g1, %lo(ticket), %o0
	call	ticket_lock_acquire, 0
	 nop
	sethi	%hi(counter), %g1
	or	%g1, %lo(counter), %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	add	%g1, 1, %g2
	sethi	%hi(counter), %g1
	or	%g1, %lo(counter), %g1
	st	%g2, [%g1]
	sethi	%hi(ticket), %g1
	or	%g1, %lo(ticket), %o0
	call	ticket_lock_release, 0
	 nop
	ld	[%fp-24], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-24]
.LL153:
	ld	[%fp-24], %g2
	ld	[%fp+72], %g1
	cmp	%g2, %g1
	blu	.LL154
	 nop
	call	sync_cores, 0
	 nop
	sethi	%hi(counter), %g1
	or	%g1, %lo(counter), %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g2
	ld	[%fp+72], %g1
	sll	%g1, 2, %g1
	xor	%g2, %g1, %g1
	subcc	%g0, %g1, %g0
	subx	%g0, -1, %g1
	b	.LL148
	 nop
.LL141:
	ld	[%fp-28], %g1
	cmp	%g1, 0
	bne	.LL155
	 nop
	st	%g0, [%fp-24]
	b	.LL156
	 nop
.LL157:
	ld	[%fp-24], %g1
	sethi	%hi(values_seen), %g2
	or	%g2, %lo(values_seen), %g2
	sll	%g1, 2, %g1
	st	%g0, [%g2+%g1]
	ld	[%fp-24], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-24]
.LL156:
	ld	[%fp-24], %g1
	cmp	%g1, 79
	bleu	.LL157
	 nop
.LL155:
	call	sync_cores, 0
	 nop
	sethi	%hi(fetch_counter), %g1
	or	%g1, %lo(fetch_counter), %o0
	call	atomic_counter_read, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-16]
	call	sync_cores, 0
	 nop
	st	%g0, [%fp-24]
	b	.LL158
	 nop
.LL161:
	ld	[%fp+76], %g2
	ld	[%fp-24], %g1
	add	%g2, %g1, %g1
	mov	%g1, %o0
	call	delay, 0
	 nop
	sethi	%hi(fetch_counter), %g1
	or	%g1, %lo(fetch_counter), %o0
	mov	1, %o1
	call	atomic_fetch_and_add, 0
	 nop
	mov	%o0, %g2
	ld	[%fp-16], %g1
	sub	%g2, %g1, %g1
	st	%g1, [%fp-12]
	ld	[%fp-12], %g1
	cmp	%g1, 79
	bleu	.LL159
	 nop
	st	%g0, [%fp-20]
	b	.LL160
	 nop
.LL159:
	ld	[%fp-28], %g1
	add	%g1, 1, %g2
	ld	[%fp-12], %g1
	sll	%g1, 2, %g3
	sethi	%hi(values_seen), %g1
	or	%g1, %lo(values_seen), %g1
	add	%g3, %g1, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	__ajit_store_word_mmu_bypass__, 0
	 nop
.LL160:
	ld	[%fp-24], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-24]
.LL158:
	ld	[%fp-24], %g2
	ld	[%fp+72], %g1
	cmp	%g2, %g1
	blu	.LL161
	 nop
	call	sync_cores, 0
	 nop
	st	%g0, [%fp-24]
	b	.LL162
	 nop
.LL164:
	ld	[%fp-24], %g1
	sll	%g1, 2, %g2
	sethi	%hi(values_seen), %g1
	or	%g1, %lo(values_seen), %g1
	add	%g2, %g1, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL163
	 nop
	st	%g0, [%fp-20]
.LL163:
	ld	[%fp-24], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-24]
.LL162:
	ld	[%fp+72], %g1
	sll	%g1, 2, %g2
	ld	[%fp-24], %g1
	cmp	%g2, %g1
	bgu	.LL164
	 nop
	ld	[%fp-20], %g1
	b	.LL148
	 nop
.LL142:
	ld	[%fp+76], %g1
	and	%g1, 3, %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-28], %g1
	cmp	%g1, 0
	bne	.LL165
	 nop
	sethi	%hi(semaphore), %g1
	or	%g1, %lo(semaphore), %g1
	ld	[%fp-8], %g2
	st	%g2, [%g1+4]
	sethi	%hi(inside), %g1
	or	%g1, %lo(inside), %g1
	st	%g0, [%g1]
	sethi	%hi(most_inside), %g1
	or	%g1, %lo(most_inside), %g1
	st	%g0, [%g1]
.LL165:
	call	sync_cores, 0
	 nop
	st	%g0, [%fp-24]
	b	.LL166
	 nop
.LL168:
	ld	[%fp+76], %g2
	ld	[%fp-24], %g1
	add	%g2, %g1, %g1
	mov	%g1, %o0
	call	delay, 0
	 nop
	sethi	%hi(semaphore), %g1
	or	%g1, %lo(semaphore), %o0
	call	semaphore_wait, 0
	 nop
	sethi	%hi(inside_lock), %g1
	or	%g1, %lo(inside_lock), %g1
	mov	%g1, %o0
	call	acquire_mutex_using_ldstub, 0
	 nop
	sethi	%hi(inside), %g1
	or	%g1, %lo(inside), %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-4]
	sethi	%hi(inside), %g1
	or	%g1, %lo(inside), %g1
	ld	[%fp-4], %g2
	st	%g2, [%g1]
	sethi	%hi(most_inside), %g1
	or	%g1, %lo(most_inside), %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g2
	ld	[%fp-4], %g1
	cmp	%g2, %g1
	bgeu	.LL167
	 nop
	sethi	%hi(most_inside), %g1
	or	%g1, %lo(most_inside), %g1
	ld	[%fp-4], %g2
	st	%g2, [%g1]
.LL167:
	sethi	%hi(inside_lock), %g1
	or	%g1, %lo(inside_lock), %g1
	mov	%g1, %o0
	call	release_mutex_using_ldstub, 0
	 nop
	ld	[%fp+76], %g2
	ld	[%fp-24], %g1
	add	%g2, %g1, %g1
	add	%g1, 1, %g1
	mov	%g1, %o0
	call	delay, 0
	 nop
	sethi	%hi(inside_lock), %g1
	or	%g1, %lo(inside_lock), %g1
	mov	%g1, %o0
	call	acquire_mutex_using_ldstub, 0
	 nop
	sethi	%hi(inside), %g1
	or	%g1, %lo(inside), %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	add	%g1, -1, %g2
	sethi	%hi(inside), %g1
	or	%g1, %lo(inside), %g1
	st	%g2, [%g1]
	sethi	%hi(inside_lock), %g1
	or	%g1, %lo(inside_lock), %g1
	mov	%g1, %o0
	call	release_mutex_using_ldstub, 0
	 nop
	sethi	%hi(semaphore), %g1
	or	%g1, %lo(semaphore), %o0
	call	semaphore_post, 0
	 nop
	ld	[%fp-24], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-24]
.LL166:
	ld	[%fp-24], %g2
	ld	[%fp+72], %g1
	cmp	%g2, %g1
	blu	.LL168
	 nop
	call	sync_cores, 0
	 nop
	sethi	%hi(most_inside), %g1
	or	%g1, %lo(most_inside), %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g2
	ld	[%fp-8], %g1
	cmp	%g2, %g1
	bgu	.LL169
	 nop
	sethi	%hi(inside), %g1
	or	%g1, %lo(inside), %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL169
	 nop
	mov	1, %g1
	b	.LL170
	 nop
.LL169:
	mov	0, %g1
.LL170:
	b	.LL148
	 nop
.LL143:
	ld	[%fp-28], %g1
	cmp	%g1, 0
	bne	.LL171
	 nop
	sethi	%hi(arrivals), %g1
	or	%g1, %lo(arrivals), %g1
	st	%g0, [%g1]
.LL171:
	call	sync_cores, 0
	 nop
	mov	1, %g1
	st	%g1, [%fp-24]
	b	.LL172
	 nop
.LL174:
	ld	[%fp+76], %g2
	ld	[%fp-24], %g1
	add	%g2, %g1, %g1
	mov	%g1, %o0
	call	delay, 0
	 nop
	sethi	%hi(inside_lock), %g1
	or	%g1, %lo(inside_lock), %g1
	mov	%g1, %o0
	call	acquire_mutex_using_ldstub, 0
	 nop
	sethi	%hi(arrivals), %g1
	or	%g1, %lo(arrivals), %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	add	%g1, 1, %g2
	sethi	%hi(arrivals), %g1
	or	%g1, %lo(arrivals), %g1
	st	%g2, [%g1]
	sethi	%hi(inside_lock), %g1
	or	%g1, %lo(inside_lock), %g1
	mov	%g1, %o0
	call	release_mutex_using_ldstub, 0
	 nop
	call	sync_cores, 0
	 nop
	sethi	%hi(arrivals), %g1
	or	%g1, %lo(arrivals), %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g2
	ld	[%fp-24], %g1
	sll	%g1, 2, %g1
	cmp	%g2, %g1
	be	.LL173
	 nop
	st	%g0, [%fp-20]
.LL173:
	call	sync_cores, 0
	 nop
	ld	[%fp-24], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-24]
.LL172:
	ld	[%fp-24], %g2
	ld	[%fp+72], %g1
	cmp	%g2, %g1
	bleu	.LL174
	 nop
	ld	[%fp-20], %g1
	b	.LL148
	 nop
.LL137:
	ld	[%fp-28], %g1
	cmp	%g1, 0
	bne	.LL175
	 nop
	st	%g0, [%fp-24]
	b	.LL176
	 nop
.LL177:
	ld	[%fp-24], %g1
	sethi	%hi(ipis_taken), %g2
	or	%g2, %lo(ipis_taken), %g2
	sll	%g1, 2, %g1
	st	%g0, [%g2+%g1]
	ld	[%fp-24], %g1
	sethi	%hi(ipis_wrong), %g2
	or	%g2, %lo(ipis_wrong), %g2
	sll	%g1, 2, %g1
	st	%g0, [%g2+%g1]
	ld	[%fp-24], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-24]
.LL176:
	ld	[%fp-24], %g1
	cmp	%g1, 3
	bleu	.LL177
	 nop
.LL175:
	call	sync_cores, 0
	 nop
	st	%g0, [%fp-24]
	b	.LL178
	 nop
.LL179:
	ld	[%fp+76], %g2
	ld	[%fp-24], %g1
	add	%g2, %g1, %g1
	mov	%g1, %o0
	call	delay, 0
	 nop
	ld	[%fp-28], %g1
	add	%g1, 1, %g1
	and	%g1, 3, %g2
	ld	[%fp-28], %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	ipi_send, 0
	 nop
	ld	[%fp-24], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-24]
.LL178:
	ld	[%fp-24], %g2
	ld	[%fp+72], %g1
	cmp	%g2, %g1
	blu	.LL179
	 nop
	st	%g0, [%fp-24]
	b	.LL180
	 nop
.LL182:
	ld	[%fp-24], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-24]
.LL180:
	ld	[%fp-28], %g1
	sll	%g1, 2, %g2
	sethi	%hi(ipis_taken), %g1
	or	%g1, %lo(ipis_taken), %g1
	add	%g2, %g1, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g2
	ld	[%fp+72], %g1
	cmp	%g2, %g1
	be	.LL181
	 nop
	ld	[%fp-24], %g2
	sethi	%hi(99328), %g1
	or	%g1, 671, %g1
	cmp	%g2, %g1
	bleu	.LL182
	 nop
.LL181:
	call	sync_cores, 0
	 nop
	ld	[%fp-28], %g1
	sll	%g1, 2, %g2
	sethi	%hi(ipis_taken), %g1
	or	%g1, %lo(ipis_taken), %g1
	add	%g2, %g1, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g2
	ld	[%fp+72], %g1
	cmp	%g2, %g1
	bne	.LL183
	 nop
	ld	[%fp-28], %g1
	sll	%g1, 2, %g2
	sethi	%hi(ipis_wrong), %g1
	or	%g1, %lo(ipis_wrong), %g1
	add	%g2, %g1, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL183
	 nop
	mov	1, %g1
	b	.LL184
	 nop
.LL183:
	mov	0, %g1
.LL184:
.LL148:
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.align 4
	.subsection	-1
	.align 4
.LL144:
	.word	.LL138
	.word	.LL139
	.word	.LL140
	.word	.LL141
	.word	.LL142
	.word	.LL143
	.previous
	.size	run_round, .-run_round
	.align 4
	.global main
	.type	main, #function
	.proc	04
main:
	save	%sp, -112, %sp
	mov	127, %g1
	st	%g1, [%fp-16]
	sethi	%hi(-2145608704), %g1
	or	%g1, 86, %g1
	st	%g1, [%fp-8]
	sethi	%hi(ipi_handler), %g1
	or	%g1, %lo(ipi_handler), %o0
	call	ipi_start_on_this_core, 0
	 nop
	call	sync_cores, 0
	 nop
	st	%g0, [%fp-12]
	b	.LL187
	 nop
.LL189:
	ld	[%fp-12], %g2
	wr	%g0, 0, %y
	nop
	nop
	nop
	udiv	%g2, 7, %g3
	mov	%g3, %g1
	sll	%g1, 3, %g1
	sub	%g1, %g3, %g1
	sub	%g2, %g1, %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %o0
	call	next_random, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g2
	wr	%g0, 0, %y
	nop
	nop
	nop
	udiv	%g2, 20, %g1
	sll	%g1, 2, %g1
	sll	%g1, 2, %g3
	add	%g1, %g3, %g1
	sub	%g2, %g1, %g1
	add	%g1, 1, %g1
	ld	[%fp-4], %o0
	mov	%g1, %o1
	ld	[%fp-8], %o2
	call	run_round, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL188
	 nop
	ld	[%fp-4], %g1
	mov	1, %g2
	sll	%g2, %g1, %g1
	xnor	%g0, %g1, %g1
	ld	[%fp-16], %g2
	and	%g2, %g1, %g1
	st	%g1, [%fp-16]
.LL188:
	call	sync_cores, 0
	 nop
	ld	[%fp-12], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-12]
.LL187:
	ld	[%fp-12], %g1
	cmp	%g1, 27
	bleu	.LL189
	 nop
	ld	[%fp-16], %o0
	mov	7, %o1
	call	report_and_halt, 0
	 nop
	mov	0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	main, .-main
	.ident	"GCC: (GNU) 4.4.3"
