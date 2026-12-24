	.file	"mmu_context_preempted.c"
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
	.type	__ajit_write_timer_control_register_via_bypass__, #function
	.proc	020
__ajit_write_timer_control_register_via_bypass__:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %o0
	sethi	%hi(-53248), %g1
	or	%g1, 256, %o1
	call	__ajit_store_word_mmu_bypass__, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	__ajit_write_timer_control_register_via_bypass__, .-__ajit_write_timer_control_register_via_bypass__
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
	b	.LL30
	 nop
.LL31:
	ld	[%fp-4], %g1
	sethi	%hi(ajit_global_interrupt_handlers), %g2
	or	%g2, %lo(ajit_global_interrupt_handlers), %g2
	sll	%g1, 2, %g1
	st	%g0, [%g2+%g1]
	ld	[%fp-4], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-4]
.LL30:
	ld	[%fp-4], %g1
	cmp	%g1, 15
	ble	.LL31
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
	bgu	.LL35
	 nop
	ld	[%fp+68], %g1
	sethi	%hi(ajit_global_interrupt_handlers), %g2
	or	%g2, %lo(ajit_global_interrupt_handlers), %g2
	sll	%g1, 2, %g1
	ld	[%fp+72], %g3
	st	%g3, [%g2+%g1]
.LL35:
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
	bleu	.LL37
	 nop
	ld	[%fp-8], %g1
	cmp	%g1, 31
	bgu	.LL37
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
	be	.LL37
	 nop
	ld	[%fp-4], %g1
	call	%g1, 0
	 nop
	st	%g0, [%fp-12]
.LL37:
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
	be	.LL39
	 nop
! 149 "/media/nehak/work/1_Research/SparcV8_model.git/compiler/include/ajit_mt_irc.h" 1
	ta 0
! 0 "" 2
.LL39:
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
	bgu	.LL41
	 nop
	ld	[%fp+72], %g1
	mov	1, %g2
	sll	%g2, %g1, %g1
	add	%g1, -1, %g1
	b	.LL42
	 nop
.LL41:
	mov	-1, %g1
.LL42:
	st	%g1, [%fp-8]
	ld	[%fp+68], %g2
	ld	[%fp-8], %g1
	xor	%g2, %g1, %g1
	subcc	%g0, %g1, %g0
	subx	%g0, -1, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	ld	[%fp+68], %g2
! 62 "validation/multicore/threads/mmu_context_preempted/../mmu_context_per_thread/../../multicore_common.h" 1
	mov %g1, %o0
	mov %g2, %o1
	ta 0
! 0 "" 2
.LL43:
	b	.LL43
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
	bne	.LL58
	 nop
	ld	[%fp+68], %g1
	st	%g0, [%g1+4]
	call	memory_fence, 0
	 nop
	ld	[%fp+68], %g1
	ld	[%fp-4], %g2
	st	%g2, [%g1+8]
	b	.LL60
	 nop
.LL58:
	ld	[%fp+68], %g1
	add	%g1, 8, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g2
	ld	[%fp-4], %g1
	cmp	%g2, %g1
	bne	.LL58
	 nop
.LL60:
	restore
	jmp	%o7+8
	 nop
	.size	barrier_wait, .-barrier_wait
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
	be	.LL66
	 nop
	mov	1, %g1
	b	.LL67
	 nop
.LL66:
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
.LL67:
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
	be	.LL72
	 nop
	mov	1, %g1
	b	.LL73
	 nop
.LL72:
	ld	[%fp-4], %g2
	ld	[%fp-8], %g1
	or	%g2, %g1, %g1
	mov	%g1, %o0
	ld	[%fp+68], %o1
	call	__ajit_store_word_mmu_bypass__, 0
	 nop
	mov	0, %g1
.LL73:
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
! 37 "/media/nehak/work/1_Research/SparcV8_model.git/compiler/sparc_common_routines/multicore_platform.h" 1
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
! 52 "/media/nehak/work/1_Research/SparcV8_model.git/compiler/sparc_common_routines/multicore_platform.h" 1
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
	.local	ipi_program_handler
	.common	ipi_program_handler,4,4
	.local	ipi_tick_handler
	.common	ipi_tick_handler,4,4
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
	ld	[%fp+68], %g1
	cmp	%g1, 0
	be	.LL84
	 nop
	sethi	%hi(ipi_program_handler), %g1
	or	%g1, %lo(ipi_program_handler), %g1
	ld	[%fp+68], %g2
	st	%g2, [%g1]
.LL84:
	mov	11, %o0
	sethi	%hi(platform_ipi_handler), %g1
	or	%g1, %lo(platform_ipi_handler), %o1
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
	.type	ipi_peek, #function
	.proc	0120
ipi_peek:
	save	%sp, -104, %sp
	call	this_core_id, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	sethi	%hi(-53248), %g2
	or	%g2, 128, %o0
	mov	%g1, %o1
	mov	0, %o2
	call	ajitIpiMessageAddress, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	add	%g1, 4, %g1
	mov	%g1, %o0
	call	__ajit_load_word_mmu_bypass__, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	ipi_peek, .-ipi_peek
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
	be	.LL93
	 nop
	ld	[%fp-12], %g1
	srl	%g1, 24, %g2
	ld	[%fp+68], %g1
	st	%g2, [%g1]
.LL93:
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
! 202 "/media/nehak/work/1_Research/SparcV8_model.git/compiler/sparc_common_routines/multicore_platform.h" 1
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
! 208 "/media/nehak/work/1_Research/SparcV8_model.git/compiler/sparc_common_routines/multicore_platform.h" 1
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
! 223 "/media/nehak/work/1_Research/SparcV8_model.git/compiler/sparc_common_routines/multicore_platform.h" 1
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
	.type	tlb_shootdown_answer, #function
	.proc	020
tlb_shootdown_answer:
	save	%sp, -104, %sp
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
	.size	tlb_shootdown_answer, .-tlb_shootdown_answer
	.align 4
	.type	platform_ipi_handler, #function
	.proc	020
platform_ipi_handler:
	save	%sp, -104, %sp
	call	ipi_peek, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	cmp	%g1, -16
	bne	.LL104
	 nop
	mov	0, %o0
	call	ipi_receive, 0
	 nop
	call	tlb_shootdown_answer, 0
	 nop
	b	.LL109
	 nop
.LL104:
	ld	[%fp-4], %g1
	cmp	%g1, -15
	bne	.LL106
	 nop
	mov	0, %o0
	call	ipi_receive, 0
	 nop
	sethi	%hi(ipi_tick_handler), %g1
	or	%g1, %lo(ipi_tick_handler), %g1
	ld	[%g1], %g1
	cmp	%g1, 0
	be	.LL110
	 nop
	sethi	%hi(ipi_tick_handler), %g1
	or	%g1, %lo(ipi_tick_handler), %g1
	ld	[%g1], %g1
	call	%g1, 0
	 nop
	b	.LL109
	 nop
.LL106:
	sethi	%hi(ipi_program_handler), %g1
	or	%g1, %lo(ipi_program_handler), %g1
	ld	[%g1], %g1
	cmp	%g1, 0
	be	.LL108
	 nop
	sethi	%hi(ipi_program_handler), %g1
	or	%g1, %lo(ipi_program_handler), %g1
	ld	[%g1], %g1
	call	%g1, 0
	 nop
	b	.LL109
	 nop
.LL108:
	mov	0, %o0
	call	ipi_receive, 0
	 nop
	b	.LL109
	 nop
.LL110:
	nop
.LL109:
	restore
	jmp	%o7+8
	 nop
	.size	platform_ipi_handler, .-platform_ipi_handler
		.pushsection ".text"
	.align 4
	.global thread_context_switch
	.type thread_context_switch, #function
thread_context_switch:
	save	%sp, -96, %sp
	rd	%psr, %l0
	or	%l0, 0xf00, %l1
	wr	%l1, %psr
	nop
	nop
	nop
	st	%fp, [%i0 + 0]
	st	%i7, [%i0 + 4]
	st	%l0, [%i0 + 8]
	save	%sp, -96, %sp
	save	%sp, -96, %sp
	save	%sp, -96, %sp
	save	%sp, -96, %sp
	save	%sp, -96, %sp
	save	%sp, -96, %sp
	restore
	restore
	restore
	restore
	restore
	restore
	mov	%i1, %g1
	ld	[%g1 + 8], %l2
	and	%l2, 0x1f, %l3
	add	%l3, 1, %l4
	and	%l4, 7, %l4
	mov	1, %l5
	sll	%l5, %l4, %l5
	wr	%l5, %wim
	nop
	nop
	nop
	rd	%psr, %l0
	andn	%l0, 0x1f, %l0
	or	%l0, %l3, %l0
	wr	%l0, %psr
	nop
	nop
	nop
	ld	[%g1 + 0], %fp
	ld	[%g1 + 4], %i7
	ld	[%g1 + 8], %l2
	sub	%fp, 96, %sp
	set	0x1f00, %l3
	and	%l2, %l3, %l2
	rd	%psr, %l0
	andn	%l0, %l3, %l0
	or	%l0, %l2, %l0
	wr	%l0, %psr
	nop
	nop
	nop
	ret
	restore
	.size thread_context_switch, .-thread_context_switch

	.align 4
	.global thread_context_start
	.type thread_context_start, #function
thread_context_start:
	call	%l0
	mov	%l1, %o0
	ta	0
	nop
	.size thread_context_start, .-thread_context_start
	.popsection

	.align 4
	.type	thread_context_make, #function
	.proc	020
thread_context_make:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	st	%i3, [%fp+80]
	st	%i4, [%fp+84]
	ld	[%fp+72], %g2
	ld	[%fp+76], %g1
	add	%g2, %g1, %g1
	and	%g1, -8, %g1
	st	%g1, [%fp-16]
	ld	[%fp-16], %g1
	add	%g1, -96, %g1
	st	%g1, [%fp-12]
	st	%g0, [%fp-4]
	b	.LL112
	 nop
.LL113:
	ld	[%fp-4], %g1
	sll	%g1, 2, %g1
	ld	[%fp-12], %g2
	add	%g2, %g1, %g1
	st	%g0, [%g1]
	ld	[%fp-4], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-4]
.LL112:
	ld	[%fp-4], %g1
	cmp	%g1, 23
	bleu	.LL113
	 nop
	ld	[%fp+80], %g2
	ld	[%fp-12], %g1
	st	%g2, [%g1]
	ld	[%fp-12], %g1
	add	%g1, 4, %g1
	ld	[%fp+84], %g2
	st	%g2, [%g1]
! 181 "/media/nehak/work/1_Research/SparcV8_model.git/compiler/sparc_common_routines/multicore_threads.h" 1
	rd %psr, %g1
! 0 "" 2
	st	%g1, [%fp-8]
	ld	[%fp-12], %g2
	ld	[%fp+68], %g1
	st	%g2, [%g1]
	sethi	%hi(thread_context_start), %g1
	or	%g1, %lo(thread_context_start), %g1
	add	%g1, -8, %g2
	ld	[%fp+68], %g1
	st	%g2, [%g1+4]
	ld	[%fp+68], %g1
	ld	[%fp-8], %g2
	st	%g2, [%g1+8]
	restore
	jmp	%o7+8
	 nop
	.size	thread_context_make, .-thread_context_make
	.align 4
	.type	thread_stack_of_this_core, #function
	.proc	0120
thread_stack_of_this_core:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	call	this_core_id, 0
	 nop
	mov	%o0, %g1
	sll	%g1, 20, %g1
	sethi	%hi(268368896), %g2
	or	%g2, 928, %g2
	sub	%g2, %g1, %g1
	st	%g1, [%fp-4]
	ld	[%fp+72], %g1
	and	%g1, -8, %g1
	st	%g1, [%fp+72]
	ld	[%fp+68], %g1
	add	%g1, 1, %g2
	ld	[%fp+72], %g1
	smul	%g2, %g1, %g2
	sethi	%hi(983040), %g1
	cmp	%g2, %g1
	bleu	.LL116
	 nop
	mov	0, %g1
	b	.LL117
	 nop
.LL116:
	ld	[%fp+68], %g1
	add	%g1, 1, %g2
	ld	[%fp+72], %g1
	smul	%g2, %g1, %g1
	ld	[%fp-4], %g2
	sub	%g2, %g1, %g1
.LL117:
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	thread_stack_of_this_core, .-thread_stack_of_this_core
	.local	threads_cores
	.common	threads_cores,288,4
	.align 4
	.type	threads_this_core, #function
	.proc	0110
threads_this_core:
	save	%sp, -96, %sp
	call	this_core_id, 0
	 nop
	mov	%o0, %g1
	sll	%g1, 3, %g1
	sll	%g1, 3, %g2
	add	%g1, %g2, %g2
	sethi	%hi(threads_cores), %g1
	or	%g1, %lo(threads_cores), %g1
	add	%g2, %g1, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	threads_this_core, .-threads_this_core
	.align 4
	.type	threads_enqueue, #function
	.proc	020
threads_enqueue:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+72], %g1
	st	%g0, [%g1+12]
	ld	[%fp+68], %g1
	ld	[%g1+44], %g1
	cmp	%g1, 0
	be	.LL122
	 nop
	ld	[%fp+68], %g1
	ld	[%g1+44], %g1
	ld	[%fp+72], %g2
	st	%g2, [%g1+12]
	b	.LL123
	 nop
.LL122:
	ld	[%fp+68], %g1
	ld	[%fp+72], %g2
	st	%g2, [%g1+40]
.LL123:
	ld	[%fp+68], %g1
	ld	[%fp+72], %g2
	st	%g2, [%g1+44]
	restore
	jmp	%o7+8
	 nop
	.size	threads_enqueue, .-threads_enqueue
	.align 4
	.type	threads_dequeue, #function
	.proc	0110
threads_dequeue:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	ld	[%g1+40], %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	cmp	%g1, 0
	be	.LL126
	 nop
	ld	[%fp-4], %g1
	ld	[%g1+12], %g2
	ld	[%fp+68], %g1
	st	%g2, [%g1+40]
	ld	[%fp+68], %g1
	ld	[%g1+40], %g1
	cmp	%g1, 0
	bne	.LL126
	 nop
	ld	[%fp+68], %g1
	st	%g0, [%g1+44]
.LL126:
	ld	[%fp-4], %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	threads_dequeue, .-threads_dequeue
	.align 4
	.type	threads_finish_switch, #function
	.proc	020
threads_finish_switch:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	ld	[%g1+48], %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	cmp	%g1, 0
	be	.LL130
	 nop
	ld	[%fp+68], %g1
	st	%g0, [%g1+48]
	call	memory_fence, 0
	 nop
	ld	[%fp-4], %g1
	mov	3, %g2
	st	%g2, [%g1+32]
.LL130:
	restore
	jmp	%o7+8
	 nop
	.size	threads_finish_switch, .-threads_finish_switch
	.align 4
	.type	threads_switch_to, #function
	.proc	020
threads_switch_to:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+68], %g1
	ld	[%g1+36], %g1
	st	%g1, [%fp-8]
	call	mmu_context, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	st	%g2, [%g1+28]
	ld	[%fp+72], %g1
	ld	[%g1+28], %g2
	ld	[%fp-4], %g1
	cmp	%g2, %g1
	be	.LL132
	 nop
	ld	[%fp+72], %g1
	ld	[%g1+28], %g1
	mov	%g1, %o0
	call	mmu_set_context, 0
	 nop
.LL132:
	ld	[%fp+72], %g1
	mov	2, %g2
	st	%g2, [%g1+32]
	ld	[%fp+68], %g1
	ld	[%fp+72], %g2
	st	%g2, [%g1+36]
	ld	[%fp+68], %g1
	ld	[%g1+60], %g1
	add	%g1, 1, %g2
	ld	[%fp+68], %g1
	st	%g2, [%g1+60]
	ld	[%fp-8], %g2
	ld	[%fp+72], %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	thread_context_switch, 0
	 nop
	ld	[%fp+68], %o0
	call	threads_finish_switch, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	threads_switch_to, .-threads_switch_to
	.align 4
	.type	threads_run, #function
	.proc	020
threads_run:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	st	%g1, [%fp-8]
	call	interrupts_off, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	call	threads_this_core, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %o0
	call	threads_finish_switch, 0
	 nop
	ld	[%fp-4], %o0
	call	interrupts_restore, 0
	 nop
	ld	[%fp-8], %g1
	ld	[%g1+16], %g1
	ld	[%fp-8], %g2
	ld	[%g2+20], %g2
	mov	%g2, %o0
	call	%g1, 0
	 nop
	call	thread_exit, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	threads_run, .-threads_run
	.align 4
	.type	threads_start_on_this_core, #function
	.proc	020
threads_start_on_this_core:
	save	%sp, -104, %sp
	call	threads_this_core, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	call	this_core_id, 0
	 nop
	mov	%o0, %g2
	ld	[%fp-4], %g1
	st	%g2, [%g1+24]
	call	mmu_context, 0
	 nop
	mov	%o0, %g2
	ld	[%fp-4], %g1
	st	%g2, [%g1+28]
	ld	[%fp-4], %g1
	mov	2, %g2
	st	%g2, [%g1+32]
	ld	[%fp-4], %g2
	ld	[%fp-4], %g1
	st	%g2, [%g1+36]
	sethi	%hi(thread_preempt_hook), %g1
	or	%g1, %lo(thread_preempt_hook), %g1
	sethi	%hi(threads_preempt), %g2
	or	%g2, %lo(threads_preempt), %g2
	st	%g2, [%g1]
	sethi	%hi(ipi_tick_handler), %g1
	or	%g1, %lo(ipi_tick_handler), %g1
	sethi	%hi(threads_tick_ipi), %g2
	or	%g2, %lo(threads_tick_ipi), %g2
	st	%g2, [%g1]
	mov	0, %o0
	call	ipi_start_on_this_core, 0
	 nop
	call	memory_fence, 0
	 nop
	ld	[%fp-4], %g1
	mov	1, %g2
	st	%g2, [%g1+56]
	restore
	jmp	%o7+8
	 nop
	.size	threads_start_on_this_core, .-threads_start_on_this_core
	.align 4
	.type	thread_create_in_mmu_context, #function
	.proc	020
thread_create_in_mmu_context:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	st	%i3, [%fp+80]
	st	%i4, [%fp+84]
	st	%i5, [%fp+88]
	call	threads_this_core, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-8]
	ld	[%fp+68], %g1
	ld	[%fp+80], %g2
	st	%g2, [%g1+16]
	ld	[%fp+68], %g1
	ld	[%fp+84], %g2
	st	%g2, [%g1+20]
	call	this_core_id, 0
	 nop
	mov	%o0, %g2
	ld	[%fp+68], %g1
	st	%g2, [%g1+24]
	ld	[%fp+68], %g1
	ld	[%fp+88], %g2
	st	%g2, [%g1+28]
	ld	[%fp+68], %g1
	mov	1, %g2
	st	%g2, [%g1+32]
	ld	[%fp+68], %g1
	mov	%g1, %o0
	ld	[%fp+72], %o1
	ld	[%fp+76], %o2
	sethi	%hi(threads_run), %g1
	or	%g1, %lo(threads_run), %o3
	ld	[%fp+68], %o4
	call	thread_context_make, 0
	 nop
	call	interrupts_off, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %o0
	ld	[%fp+68], %o1
	call	threads_enqueue, 0
	 nop
	ld	[%fp-4], %o0
	call	interrupts_restore, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	thread_create_in_mmu_context, .-thread_create_in_mmu_context
	.align 4
	.type	thread_create, #function
	.proc	020
thread_create:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	st	%i3, [%fp+80]
	st	%i4, [%fp+84]
	call	mmu_context, 0
	 nop
	mov	%o0, %g1
	ld	[%fp+68], %o0
	ld	[%fp+72], %o1
	ld	[%fp+76], %o2
	ld	[%fp+80], %o3
	ld	[%fp+84], %o4
	mov	%g1, %o5
	call	thread_create_in_mmu_context, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	thread_create, .-thread_create
	.align 4
	.global thread_yield
	.type	thread_yield, #function
	.proc	020
thread_yield:
	save	%sp, -112, %sp
	call	threads_this_core, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-12]
	call	interrupts_off, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %g1
	ld	[%g1+56], %g1
	cmp	%g1, 0
	be	.LL143
	 nop
	ld	[%fp-12], %o0
	call	threads_dequeue, 0
	 nop
	mov	%o0, %g1
	b	.LL144
	 nop
.LL143:
	mov	0, %g1
.LL144:
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	cmp	%g1, 0
	be	.LL145
	 nop
	ld	[%fp-12], %g1
	ld	[%g1+36], %g1
	mov	1, %g2
	st	%g2, [%g1+32]
	ld	[%fp-12], %g1
	ld	[%g1+36], %g1
	ld	[%fp-12], %o0
	mov	%g1, %o1
	call	threads_enqueue, 0
	 nop
	ld	[%fp-12], %o0
	ld	[%fp-4], %o1
	call	threads_switch_to, 0
	 nop
.LL145:
	ld	[%fp-8], %o0
	call	interrupts_restore, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	thread_yield, .-thread_yield
	.align 4
	.global thread_exit
	.type	thread_exit, #function
	.proc	020
thread_exit:
	save	%sp, -104, %sp
	call	threads_this_core, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-8]
	call	interrupts_off, 0
	 nop
	ld	[%fp-8], %o0
	call	threads_dequeue, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	cmp	%g1, 0
	be	.LL148
	 nop
	ld	[%fp-8], %g1
	ld	[%g1+36], %g2
	ld	[%fp-8], %g1
	cmp	%g2, %g1
	bne	.LL149
	 nop
.LL148:
! 389 "/media/nehak/work/1_Research/SparcV8_model.git/compiler/sparc_common_routines/multicore_threads.h" 1
	ta 0
! 0 "" 2
.LL149:
	ld	[%fp-8], %g1
	ld	[%g1+36], %g2
	ld	[%fp-8], %g1
	st	%g2, [%g1+48]
	ld	[%fp-8], %o0
	ld	[%fp-4], %o1
	call	threads_switch_to, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	thread_exit, .-thread_exit
	.align 4
	.type	thread_done, #function
	.proc	04
thread_done:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	add	%g1, 32, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	xor	%g1, 3, %g1
	subcc	%g0, %g1, %g0
	subx	%g0, -1, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	thread_done, .-thread_done
	.align 4
	.type	thread_join, #function
	.proc	020
thread_join:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	b	.LL154
	 nop
.LL155:
	call	thread_yield, 0
	 nop
.LL154:
	ld	[%fp+68], %o0
	call	thread_done, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	be	.LL155
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	thread_join, .-thread_join
	.local	threads_tick_counts
	.common	threads_tick_counts,4,4
	.align 4
	.type	threads_timer_handler, #function
	.proc	020
threads_timer_handler:
	save	%sp, -104, %sp
	call	this_core_id, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	mov	0, %o0
	call	__ajit_write_timer_control_register_via_bypass__, 0
	 nop
	ld	[%fp-4], %g2
	sethi	%hi(threads_cores), %g1
	or	%g1, %lo(threads_cores), %g3
	mov	%g2, %g1
	sll	%g1, 3, %g1
	sll	%g1, 3, %g4
	add	%g1, %g4, %g1
	add	%g3, %g1, %g1
	ld	[%g1+68], %g1
	add	%g1, 1, %g3
	sethi	%hi(threads_cores), %g1
	or	%g1, %lo(threads_cores), %g4
	mov	%g2, %g1
	sll	%g1, 3, %g1
	sll	%g1, 3, %g2
	add	%g1, %g2, %g1
	add	%g4, %g1, %g1
	st	%g3, [%g1+68]
	ld	[%fp-4], %g1
	sethi	%hi(threads_cores), %g2
	or	%g2, %lo(threads_cores), %g2
	sll	%g1, 3, %g1
	sll	%g1, 3, %g3
	add	%g1, %g3, %g1
	add	%g2, %g1, %g1
	mov	1, %g2
	st	%g2, [%g1+52]
	st	%g0, [%fp-8]
	b	.LL158
	 nop
.LL160:
	ld	[%fp-8], %g2
	ld	[%fp-4], %g1
	cmp	%g2, %g1
	be	.LL159
	 nop
	ld	[%fp-8], %g1
	sll	%g1, 3, %g1
	sll	%g1, 3, %g2
	add	%g1, %g2, %g1
	add	%g1, 56, %g2
	sethi	%hi(threads_cores), %g1
	or	%g1, %lo(threads_cores), %g1
	add	%g2, %g1, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	be	.LL159
	 nop
	ld	[%fp-8], %o0
	call	ipi_pending, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL159
	 nop
	ld	[%fp-8], %o0
	mov	-15, %o1
	call	ipi_try_send, 0
	 nop
.LL159:
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
.LL158:
	ld	[%fp-8], %g1
	cmp	%g1, 3
	bleu	.LL160
	 nop
	sethi	%hi(threads_tick_counts), %g1
	or	%g1, %lo(threads_tick_counts), %g1
	ld	[%g1], %g1
	cmp	%g1, 0
	be	.LL162
	 nop
	sethi	%hi(threads_tick_counts), %g1
	or	%g1, %lo(threads_tick_counts), %g1
	ld	[%g1], %g1
	add	%g1, %g1, %g1
	or	%g1, 1, %g1
	mov	%g1, %o0
	call	__ajit_write_timer_control_register_via_bypass__, 0
	 nop
.LL162:
	restore
	jmp	%o7+8
	 nop
	.size	threads_timer_handler, .-threads_timer_handler
	.align 4
	.type	threads_tick_ipi, #function
	.proc	020
threads_tick_ipi:
	save	%sp, -104, %sp
	call	threads_this_core, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	ld	[%g1+68], %g1
	add	%g1, 1, %g2
	ld	[%fp-4], %g1
	st	%g2, [%g1+68]
	ld	[%fp-4], %g1
	mov	1, %g2
	st	%g2, [%g1+52]
	restore
	jmp	%o7+8
	 nop
	.size	threads_tick_ipi, .-threads_tick_ipi
	.align 4
	.type	threads_save_fpu, #function
	.proc	020
threads_save_fpu:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
! 466 "/media/nehak/work/1_Research/SparcV8_model.git/compiler/sparc_common_routines/multicore_threads.h" 1
	std %f0, [%g1 + 0]
	std %f2, [%g1 + 8]
	std %f4, [%g1 + 16]
	std %f6, [%g1 + 24]
	std %f8, [%g1 + 32]
	std %f10, [%g1 + 40]
	std %f12, [%g1 + 48]
	std %f14, [%g1 + 56]
	std %f16, [%g1 + 64]
	std %f18, [%g1 + 72]
	std %f20, [%g1 + 80]
	std %f22, [%g1 + 88]
	std %f24, [%g1 + 96]
	std %f26, [%g1 + 104]
	std %f28, [%g1 + 112]
	std %f30, [%g1 + 120]
	st %fsr, [%g1 + 128]
! 0 "" 2
	restore
	jmp	%o7+8
	 nop
	.size	threads_save_fpu, .-threads_save_fpu
	.align 4
	.type	threads_restore_fpu, #function
	.proc	020
threads_restore_fpu:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
! 477 "/media/nehak/work/1_Research/SparcV8_model.git/compiler/sparc_common_routines/multicore_threads.h" 1
	ldd [%g1 + 0], %f0
	ldd [%g1 + 8], %f2
	ldd [%g1 + 16], %f4
	ldd [%g1 + 24], %f6
	ldd [%g1 + 32], %f8
	ldd [%g1 + 40], %f10
	ldd [%g1 + 48], %f12
	ldd [%g1 + 56], %f14
	ldd [%g1 + 64], %f16
	ldd [%g1 + 72], %f18
	ldd [%g1 + 80], %f20
	ldd [%g1 + 88], %f22
	ldd [%g1 + 96], %f24
	ldd [%g1 + 104], %f26
	ldd [%g1 + 112], %f28
	ldd [%g1 + 120], %f30
	ld [%g1 + 128], %fsr
! 0 "" 2
	restore
	jmp	%o7+8
	 nop
	.size	threads_restore_fpu, .-threads_restore_fpu
	.align 4
	.type	threads_preempt, #function
	.proc	020
threads_preempt:
	save	%sp, -240, %sp
	st	%i0, [%fp+68]
	call	threads_this_core, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	ld	[%g1+52], %g1
	cmp	%g1, 0
	be	.LL176
	 nop
.LL170:
	ld	[%fp-8], %g1
	st	%g0, [%g1+52]
	ld	[%fp-8], %g1
	ld	[%g1+56], %g1
	cmp	%g1, 0
	be	.LL177
	 nop
.LL172:
	ld	[%fp-8], %o0
	call	threads_dequeue, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	cmp	%g1, 0
	be	.LL178
	 nop
.LL173:
	ld	[%fp-8], %g1
	ld	[%g1+64], %g1
	add	%g1, 1, %g2
	ld	[%fp-8], %g1
	st	%g2, [%g1+64]
	ld	[%fp-8], %g1
	ld	[%g1+36], %g1
	mov	1, %g2
	st	%g2, [%g1+32]
	ld	[%fp-8], %g1
	ld	[%g1+36], %g1
	ld	[%fp-8], %o0
	mov	%g1, %o1
	call	threads_enqueue, 0
	 nop
	ld	[%fp+68], %g2
	sethi	%hi(4096), %g1
	and	%g2, %g1, %g1
	cmp	%g1, 0
	be	.LL174
	 nop
	add	%fp, -144, %g1
	mov	%g1, %o0
	call	threads_save_fpu, 0
	 nop
	ld	[%fp-8], %o0
	ld	[%fp-4], %o1
	call	threads_switch_to, 0
	 nop
	add	%fp, -144, %g1
	mov	%g1, %o0
	call	threads_restore_fpu, 0
	 nop
	b	.LL175
	 nop
.LL174:
	ld	[%fp-8], %o0
	ld	[%fp-4], %o1
	call	threads_switch_to, 0
	 nop
	b	.LL175
	 nop
.LL176:
	nop
	b	.LL175
	 nop
.LL177:
	nop
	b	.LL175
	 nop
.LL178:
	nop
.LL175:
	restore
	jmp	%o7+8
	 nop
	.size	threads_preempt, .-threads_preempt
	.align 4
	.type	threads_start_preemption, #function
	.proc	020
threads_start_preemption:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	call	this_core_id, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	sethi	%hi(threads_tick_counts), %g1
	or	%g1, %lo(threads_tick_counts), %g1
	ld	[%fp+68], %g2
	st	%g2, [%g1]
	mov	10, %o0
	sethi	%hi(threads_timer_handler), %g1
	or	%g1, %lo(threads_timer_handler), %o1
	call	ajit_set_interrupt_handler, 0
	 nop
	ld	[%fp-4], %l0
	ld	[%fp-4], %g1
	mov	%g1, %o0
	mov	0, %o1
	call	readInterruptControlRegister, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %o0
	call	ajitInterruptControlWritableBits, 0
	 nop
	mov	%o0, %g1
	or	%g1, 1025, %g1
	mov	%l0, %o0
	mov	0, %o1
	mov	%g1, %o2
	call	writeInterruptControlRegister, 0
	 nop
	ld	[%fp+68], %g1
	add	%g1, %g1, %g1
	or	%g1, 1, %g1
	mov	%g1, %o0
	call	__ajit_write_timer_control_register_via_bypass__, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	threads_start_preemption, .-threads_start_preemption
	.align 4
	.type	threads_stop_preemption, #function
	.proc	020
threads_stop_preemption:
	save	%sp, -104, %sp
	call	interrupts_off, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	sethi	%hi(threads_tick_counts), %g1
	or	%g1, %lo(threads_tick_counts), %g1
	st	%g0, [%g1]
	mov	0, %o0
	call	__ajit_write_timer_control_register_via_bypass__, 0
	 nop
	ld	[%fp-4], %o0
	call	interrupts_restore, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	threads_stop_preemption, .-threads_stop_preemption
	.align 4
	.type	thread_stack, #function
	.proc	0120
thread_stack:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %o0
	sethi	%hi(8192), %o1
	call	thread_stack_of_this_core, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	thread_stack, .-thread_stack
	.local	threads_test_barrier
	.common	threads_test_barrier,28,4
	.align 4
	.type	sync_cores, #function
	.proc	020
sync_cores:
	save	%sp, -96, %sp
	sethi	%hi(threads_test_barrier), %g1
	or	%g1, %lo(threads_test_barrier), %o0
	mov	4, %o1
	call	barrier_wait, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	sync_cores, .-sync_cores
	.local	context_table
	.common	context_table,1024,1024
	.local	l1_tables
	.common	l1_tables,4096,1024
	.local	l2_tables
	.common	l2_tables,1024,1024
	.local	l3_tables
	.common	l3_tables,1024,1024
	.local	threads
	.common	threads,432,4
	.local	seen_ok
	.common	seen_ok,48,4
	.local	context_ok
	.common	context_ok,48,4
	.align 4
	.type	build_tables, #function
	.proc	020
build_tables:
	save	%sp, -176, %sp
	st	%g0, [%fp-80]
	b	.LL188
	 nop
.LL199:
	ld	[%fp-80], %g1
	ld	[%fp-80], %g2
	sll	%g2, 8, %g3
	sethi	%hi(l3_tables), %g2
	or	%g2, %lo(l3_tables), %g2
	add	%g3, %g2, %g2
	st	%g2, [%fp-72]
	ld	[%fp-72], %g2
	st	%g2, [%fp-68]
	ld	[%fp-68], %g2
	srl	%g2, 6, %g2
	sll	%g2, 2, %g2
	or	%g2, 1, %g2
	mov	%g2, %g3
	sethi	%hi(l2_tables), %g2
	or	%g2, %lo(l2_tables), %g2
	sll	%g1, 8, %g1
	st	%g3, [%g2+%g1]
	sethi	%hi(l1_tables), %g1
	or	%g1, %lo(l1_tables), %g2
	ld	[%fp-80], %g1
	sll	%g1, 10, %g1
	add	%g2, %g1, %g2
	ld	[%fp-80], %g1
	sll	%g1, 8, %g3
	sethi	%hi(l2_tables), %g1
	or	%g1, %lo(l2_tables), %g1
	add	%g3, %g1, %g1
	st	%g1, [%fp-64]
	ld	[%fp-64], %g1
	st	%g1, [%fp-60]
	ld	[%fp-60], %g1
	srl	%g1, 6, %g1
	sll	%g1, 2, %g1
	or	%g1, 1, %g1
	st	%g2, [%fp-52]
	st	%g1, [%fp-56]
	st	%g0, [%fp-48]
	b	.LL189
	 nop
.LL190:
	ld	[%fp-48], %g1
	sll	%g1, 2, %g1
	ld	[%fp-52], %g2
	add	%g2, %g1, %g1
	st	%g0, [%g1]
	ld	[%fp-48], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-48]
.LL189:
	ld	[%fp-48], %g1
	cmp	%g1, 255
	ble	.LL190
	 nop
	st	%g0, [%fp-36]
	mov	3, %g1
	st	%g1, [%fp-40]
	mov	1, %g1
	st	%g1, [%fp-44]
	ld	[%fp-36], %g1
	srl	%g1, 12, %g1
	sll	%g1, 8, %g2
	ld	[%fp-44], %g1
	cmp	%g1, 0
	be	.LL191
	 nop
	mov	128, %g1
	b	.LL192
	 nop
.LL191:
	mov	0, %g1
.LL192:
	or	%g2, %g1, %g2
	ld	[%fp-40], %g1
	sll	%g1, 2, %g1
	or	%g2, %g1, %g1
	or	%g1, 2, %g1
	mov	%g1, %g2
	ld	[%fp-52], %g1
	st	%g2, [%g1]
	ld	[%fp-52], %g1
	add	%g1, 60, %g2
	sethi	%hi(251658240), %g1
	st	%g1, [%fp-24]
	mov	3, %g1
	st	%g1, [%fp-28]
	mov	1, %g1
	st	%g1, [%fp-32]
	ld	[%fp-24], %g1
	srl	%g1, 12, %g1
	sll	%g1, 8, %g3
	ld	[%fp-32], %g1
	cmp	%g1, 0
	be	.LL193
	 nop
	mov	128, %g1
	b	.LL194
	 nop
.LL193:
	mov	0, %g1
.LL194:
	or	%g3, %g1, %g3
	ld	[%fp-28], %g1
	sll	%g1, 2, %g1
	or	%g3, %g1, %g1
	or	%g1, 2, %g1
	st	%g1, [%g2]
	ld	[%fp-52], %g1
	add	%g1, 64, %g1
	ld	[%fp-56], %g2
	st	%g2, [%g1]
	ld	[%fp-80], %g1
	ld	[%fp-80], %g2
	sll	%g2, 10, %g3
	sethi	%hi(l1_tables), %g2
	or	%g2, %lo(l1_tables), %g2
	add	%g3, %g2, %g2
	st	%g2, [%fp-20]
	ld	[%fp-20], %g2
	st	%g2, [%fp-16]
	ld	[%fp-16], %g2
	srl	%g2, 6, %g2
	sll	%g2, 2, %g2
	or	%g2, 1, %g2
	mov	%g2, %g3
	sethi	%hi(context_table), %g2
	or	%g2, %lo(context_table), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	st	%g0, [%fp-76]
	b	.LL195
	 nop
.LL198:
	ld	[%fp-80], %o5
	ld	[%fp-76], %g1
	add	%g1, 16, %g1
	sll	%g1, 12, %g2
	sethi	%hi(268435456), %g1
	or	%g2, %g1, %g1
	srl	%g1, 12, %g1
	and	%g1, 63, %g4
	ld	[%fp-80], %g1
	sll	%g1, 2, %g2
	ld	[%fp-76], %g1
	add	%g2, %g1, %g1
	add	%g1, 512, %g1
	sll	%g1, 12, %g1
	st	%g1, [%fp-4]
	mov	3, %g1
	st	%g1, [%fp-8]
	mov	1, %g1
	st	%g1, [%fp-12]
	ld	[%fp-4], %g1
	srl	%g1, 12, %g1
	sll	%g1, 8, %g2
	ld	[%fp-12], %g1
	cmp	%g1, 0
	be	.LL196
	 nop
	mov	128, %g1
	b	.LL197
	 nop
.LL196:
	mov	0, %g1
.LL197:
	or	%g2, %g1, %g2
	ld	[%fp-8], %g1
	sll	%g1, 2, %g1
	or	%g2, %g1, %g1
	or	%g1, 2, %g1
	mov	%g1, %g3
	sethi	%hi(l3_tables), %g1
	or	%g1, %lo(l3_tables), %g2
	sll	%o5, 6, %g1
	add	%g1, %g4, %g1
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	ld	[%fp-76], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-76]
.LL195:
	ld	[%fp-76], %g1
	cmp	%g1, 3
	bleu	.LL198
	 nop
	ld	[%fp-80], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-80]
.LL188:
	ld	[%fp-80], %g1
	cmp	%g1, 3
	bleu	.LL199
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	build_tables, .-build_tables
	.align 4
	.type	mark, #function
	.proc	016
mark:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+68], %g1
	sll	%g1, 24, %l0
	call	this_core_id, 0
	 nop
	mov	%o0, %g1
	sll	%g1, 16, %g1
	or	%l0, %g1, %g2
	ld	[%fp+72], %g1
	or	%g2, %g1, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	mark, .-mark
	.align 4
	.type	writer, #function
	.proc	020
writer:
	save	%sp, -128, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	st	%g1, [%fp-28]
	call	this_core_id, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-24]
	ld	[%fp-24], %g1
	add	%g1, 16, %g1
	sll	%g1, 12, %g2
	sethi	%hi(268435456), %g1
	or	%g2, %g1, %g1
	st	%g1, [%fp-12]
	mov	1, %g1
	st	%g1, [%fp-8]
	mov	1, %g1
	st	%g1, [%fp-4]
	ld	[%fp-28], %g1
	cmp	%g1, 2
	bne	.LL204
	 nop
	mov	3, %o0
	call	mmu_set_context, 0
	 nop
.LL204:
	call	mmu_context, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-16]
	ld	[%fp-28], %g1
	add	%g1, 1, %g2
	ld	[%fp-16], %g1
	cmp	%g2, %g1
	be	.LL205
	 nop
	st	%g0, [%fp-4]
.LL205:
	st	%g0, [%fp-20]
	b	.LL206
	 nop
.LL211:
	ld	[%fp-16], %o0
	ld	[%fp-20], %o1
	call	mark, 0
	 nop
	mov	%o0, %g2
	ld	[%fp-12], %g1
	st	%g2, [%g1]
	st	%g0, [%fp-32]
	b	.LL207
	 nop
.LL208:
	ld	[%fp-32], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-32]
.LL207:
	ld	[%fp-32], %g1
	cmp	%g1, 19
	ble	.LL208
	 nop
	ld	[%fp-12], %g1
	ld	[%g1], %l0
	ld	[%fp-16], %o0
	ld	[%fp-20], %o1
	call	mark, 0
	 nop
	mov	%o0, %g1
	cmp	%l0, %g1
	be	.LL209
	 nop
	st	%g0, [%fp-8]
.LL209:
	call	mmu_context, 0
	 nop
	mov	%o0, %g2
	ld	[%fp-16], %g1
	cmp	%g2, %g1
	be	.LL210
	 nop
	st	%g0, [%fp-4]
.LL210:
	ld	[%fp-20], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-20]
.LL206:
	ld	[%fp-20], %g1
	cmp	%g1, 199
	bleu	.LL211
	 nop
	ld	[%fp-24], %g2
	ld	[%fp-28], %g4
	sethi	%hi(seen_ok), %g1
	or	%g1, %lo(seen_ok), %g3
	mov	%g2, %g1
	add	%g1, %g1, %g1
	add	%g1, %g2, %g1
	add	%g1, %g4, %g1
	sll	%g1, 2, %g1
	ld	[%fp-8], %g2
	st	%g2, [%g3+%g1]
	ld	[%fp-24], %g2
	ld	[%fp-28], %g4
	sethi	%hi(context_ok), %g1
	or	%g1, %lo(context_ok), %g3
	mov	%g2, %g1
	add	%g1, %g1, %g1
	add	%g1, %g2, %g1
	add	%g1, %g4, %g1
	sll	%g1, 2, %g1
	ld	[%fp-4], %g2
	st	%g2, [%g3+%g1]
	restore
	jmp	%o7+8
	 nop
	.size	writer, .-writer
	.align 4
	.global main
	.type	main, #function
	.proc	04
main:
	save	%sp, -152, %sp
	st	%g0, [%fp-56]
	call	this_core_id, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-52]
	mov	1, %g1
	st	%g1, [%fp-40]
	ld	[%fp-52], %g1
	add	%g1, 16, %g1
	sll	%g1, 12, %g2
	sethi	%hi(268435456), %g1
	or	%g2, %g1, %g1
	st	%g1, [%fp-36]
	ld	[%fp-52], %g1
	cmp	%g1, 0
	bne	.LL214
	 nop
	call	build_tables, 0
	 nop
	mov	1, %o0
	sethi	%hi(-54272), %g1
	or	%g1, 48, %o1
	call	__ajit_store_word_mmu_bypass__, 0
	 nop
.LL214:
	sethi	%hi(-54272), %g1
	or	%g1, 48, %o0
	call	__ajit_load_word_mmu_bypass__, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 1
	bne	.LL214
	 nop
	sethi	%hi(context_table), %g1
	or	%g1, %lo(context_table), %g1
	st	%g1, [%fp-32]
	ld	[%fp-32], %g1
	st	%g1, [%fp-28]
	ld	[%fp-28], %g1
	srl	%g1, 6, %g1
	sll	%g1, 2, %g1
	or	%g1, 1, %g1
	st	%g1, [%fp-20]
	mov	256, %g1
	st	%g1, [%fp-24]
	ld	[%fp-20], %g1
	ld	[%fp-24], %g2
! 96 "validation/multicore/threads/mmu_context_preempted/../mmu_context_per_thread/../../../sparc_core/c/mmu/mmu_common.h" 1
	sta %g1, [%g2] 0x04
! 0 "" 2
	st	%g0, [%fp-12]
	mov	512, %g1
	st	%g1, [%fp-16]
	ld	[%fp-12], %g1
	ld	[%fp-16], %g2
! 96 "validation/multicore/threads/mmu_context_preempted/../mmu_context_per_thread/../../../sparc_core/c/mmu/mmu_common.h" 1
	sta %g1, [%g2] 0x04
! 0 "" 2
	mov	1, %g1
	st	%g1, [%fp-4]
	st	%g0, [%fp-8]
	ld	[%fp-4], %g1
	ld	[%fp-8], %g2
! 96 "validation/multicore/threads/mmu_context_preempted/../mmu_context_per_thread/../../../sparc_core/c/mmu/mmu_common.h" 1
	sta %g1, [%g2] 0x04
! 0 "" 2
	call	threads_start_on_this_core, 0
	 nop
	sethi	%hi(threads), %g1
	or	%g1, %lo(threads), %g2
	ld	[%fp-52], %g1
	smul	%g1, 108, %g1
	add	%g2, %g1, %l0
	mov	0, %o0
	call	thread_stack, 0
	 nop
	mov	%o0, %g1
	mov	%l0, %o0
	mov	%g1, %o1
	sethi	%hi(8192), %o2
	sethi	%hi(writer), %g1
	or	%g1, %lo(writer), %o3
	mov	0, %o4
	mov	1, %o5
	call	thread_create_in_mmu_context, 0
	 nop
	sethi	%hi(threads), %g1
	or	%g1, %lo(threads), %g2
	ld	[%fp-52], %g1
	smul	%g1, 108, %g1
	add	%g1, 36, %g1
	add	%g2, %g1, %l0
	mov	1, %o0
	call	thread_stack, 0
	 nop
	mov	%o0, %g1
	mov	%l0, %o0
	mov	%g1, %o1
	sethi	%hi(8192), %o2
	sethi	%hi(writer), %g1
	or	%g1, %lo(writer), %o3
	mov	1, %o4
	mov	2, %o5
	call	thread_create_in_mmu_context, 0
	 nop
	sethi	%hi(threads), %g1
	or	%g1, %lo(threads), %g2
	ld	[%fp-52], %g1
	smul	%g1, 108, %g1
	add	%g1, 72, %g1
	add	%g2, %g1, %l0
	mov	2, %o0
	call	thread_stack, 0
	 nop
	mov	%o0, %g1
	mov	%l0, %o0
	mov	%g1, %o1
	sethi	%hi(8192), %o2
	sethi	%hi(writer), %g1
	or	%g1, %lo(writer), %o3
	mov	2, %o4
	call	thread_create, 0
	 nop
	call	sync_cores, 0
	 nop
	ld	[%fp-52], %g1
	cmp	%g1, 0
	bne	.LL215
	 nop
	sethi	%hi(19456), %g1
	or	%g1, 544, %o0
	call	threads_start_preemption, 0
	 nop
.LL215:
	st	%g0, [%fp-44]
	b	.LL216
	 nop
.LL218:
	mov	0, %o0
	ld	[%fp-44], %o1
	call	mark, 0
	 nop
	mov	%o0, %g2
	ld	[%fp-36], %g1
	st	%g2, [%g1]
	call	thread_yield, 0
	 nop
	ld	[%fp-36], %g1
	ld	[%g1], %l0
	mov	0, %o0
	ld	[%fp-44], %o1
	call	mark, 0
	 nop
	mov	%o0, %g1
	cmp	%l0, %g1
	be	.LL217
	 nop
	st	%g0, [%fp-40]
.LL217:
	ld	[%fp-44], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-44]
.LL216:
	ld	[%fp-44], %g1
	cmp	%g1, 99
	bleu	.LL218
	 nop
	st	%g0, [%fp-48]
	b	.LL219
	 nop
.LL220:
	sethi	%hi(threads), %g1
	or	%g1, %lo(threads), %g2
	ld	[%fp-52], %g1
	smul	%g1, 108, %g3
	ld	[%fp-48], %g1
	sll	%g1, 2, %g1
	sll	%g1, 3, %g4
	add	%g1, %g4, %g1
	add	%g3, %g1, %g1
	add	%g2, %g1, %g1
	mov	%g1, %o0
	call	thread_join, 0
	 nop
	ld	[%fp-48], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-48]
.LL219:
	ld	[%fp-48], %g1
	cmp	%g1, 2
	bleu	.LL220
	 nop
	ld	[%fp-40], %g1
	cmp	%g1, 0
	be	.LL221
	 nop
	ld	[%fp-52], %g2
	sethi	%hi(seen_ok), %g1
	or	%g1, %lo(seen_ok), %g3
	mov	%g2, %g1
	add	%g1, %g1, %g1
	add	%g1, %g2, %g1
	sll	%g1, 2, %g1
	ld	[%g3+%g1], %g1
	cmp	%g1, 0
	be	.LL221
	 nop
	ld	[%fp-52], %g2
	sethi	%hi(seen_ok), %g1
	or	%g1, %lo(seen_ok), %g3
	mov	%g2, %g1
	add	%g1, %g1, %g1
	add	%g1, %g2, %g1
	add	%g1, 1, %g1
	sll	%g1, 2, %g1
	ld	[%g3+%g1], %g1
	cmp	%g1, 0
	be	.LL221
	 nop
	ld	[%fp-52], %g2
	sethi	%hi(seen_ok), %g1
	or	%g1, %lo(seen_ok), %g3
	mov	%g2, %g1
	add	%g1, %g1, %g1
	add	%g1, %g2, %g1
	sll	%g1, 2, %g1
	add	%g3, %g1, %g1
	ld	[%g1+8], %g1
	cmp	%g1, 0
	be	.LL221
	 nop
	ld	[%fp-56], %g1
	or	%g1, 1, %g1
	st	%g1, [%fp-56]
.LL221:
	ld	[%fp-52], %g1
	add	%g1, 512, %g1
	sll	%g1, 12, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %l0
	mov	0, %o0
	mov	99, %o1
	call	mark, 0
	 nop
	mov	%o0, %g1
	cmp	%l0, %g1
	bne	.LL222
	 nop
	ld	[%fp-52], %g1
	add	%g1, 516, %g1
	sll	%g1, 12, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %l0
	mov	1, %o0
	mov	199, %o1
	call	mark, 0
	 nop
	mov	%o0, %g1
	cmp	%l0, %g1
	bne	.LL222
	 nop
	ld	[%fp-52], %g1
	add	%g1, 520, %g1
	sll	%g1, 12, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %l0
	mov	2, %o0
	mov	199, %o1
	call	mark, 0
	 nop
	mov	%o0, %g1
	cmp	%l0, %g1
	bne	.LL222
	 nop
	ld	[%fp-52], %g1
	add	%g1, 524, %g1
	sll	%g1, 12, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %l0
	mov	3, %o0
	mov	199, %o1
	call	mark, 0
	 nop
	mov	%o0, %g1
	cmp	%l0, %g1
	bne	.LL222
	 nop
	ld	[%fp-56], %g1
	or	%g1, 2, %g1
	st	%g1, [%fp-56]
.LL222:
	ld	[%fp-52], %g2
	sethi	%hi(context_ok), %g1
	or	%g1, %lo(context_ok), %g3
	mov	%g2, %g1
	add	%g1, %g1, %g1
	add	%g1, %g2, %g1
	sll	%g1, 2, %g1
	ld	[%g3+%g1], %g1
	cmp	%g1, 0
	be	.LL223
	 nop
	ld	[%fp-52], %g2
	sethi	%hi(context_ok), %g1
	or	%g1, %lo(context_ok), %g3
	mov	%g2, %g1
	add	%g1, %g1, %g1
	add	%g1, %g2, %g1
	add	%g1, 1, %g1
	sll	%g1, 2, %g1
	ld	[%g3+%g1], %g1
	cmp	%g1, 0
	be	.LL223
	 nop
	call	mmu_context, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL223
	 nop
	ld	[%fp-56], %g1
	or	%g1, 4, %g1
	st	%g1, [%fp-56]
.LL223:
	ld	[%fp-52], %g2
	sethi	%hi(context_ok), %g1
	or	%g1, %lo(context_ok), %g3
	mov	%g2, %g1
	add	%g1, %g1, %g1
	add	%g1, %g2, %g1
	sll	%g1, 2, %g1
	add	%g3, %g1, %g1
	ld	[%g1+8], %g1
	cmp	%g1, 0
	be	.LL224
	 nop
	ld	[%fp-56], %g1
	or	%g1, 8, %g1
	st	%g1, [%fp-56]
.LL224:
	ld	[%fp-52], %g1
	sethi	%hi(threads_cores), %g2
	or	%g2, %lo(threads_cores), %g2
	sll	%g1, 3, %g1
	sll	%g1, 3, %g3
	add	%g1, %g3, %g1
	add	%g2, %g1, %g1
	ld	[%g1+64], %g1
	cmp	%g1, 3
	bleu	.LL225
	 nop
	ld	[%fp-56], %g1
	or	%g1, 16, %g1
	st	%g1, [%fp-56]
.LL225:
	call	sync_cores, 0
	 nop
	ld	[%fp-52], %g1
	cmp	%g1, 0
	bne	.LL226
	 nop
	call	threads_stop_preemption, 0
	 nop
.LL226:
	ld	[%fp-56], %o0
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
