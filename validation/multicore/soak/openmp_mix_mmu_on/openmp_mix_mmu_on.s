	.file	"openmp_mix_mmu_on.c"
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
	b	.LL22
	 nop
.LL23:
	ld	[%fp-4], %o0
	call	read_shared_byte, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL23
	 nop
.LL22:
	ld	[%fp-4], %o0
	call	atomic_ldstub, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL23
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
	b	.LL28
	 nop
.LL29:
	ld	[%fp-4], %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL29
	 nop
.LL28:
	ld	[%fp-4], %o0
	mov	1, %o1
	call	atomic_swap, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL29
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
	b	.LL48
	 nop
.LL49:
	ld	[%fp-4], %g1
	sethi	%hi(ajit_global_interrupt_handlers), %g2
	or	%g2, %lo(ajit_global_interrupt_handlers), %g2
	sll	%g1, 2, %g1
	st	%g0, [%g2+%g1]
	ld	[%fp-4], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-4]
.LL48:
	ld	[%fp-4], %g1
	cmp	%g1, 15
	ble	.LL49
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
	bgu	.LL53
	 nop
	ld	[%fp+68], %g1
	sethi	%hi(ajit_global_interrupt_handlers), %g2
	or	%g2, %lo(ajit_global_interrupt_handlers), %g2
	sll	%g1, 2, %g1
	ld	[%fp+72], %g3
	st	%g3, [%g2+%g1]
.LL53:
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
	bleu	.LL55
	 nop
	ld	[%fp-8], %g1
	cmp	%g1, 31
	bgu	.LL55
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
	be	.LL55
	 nop
	ld	[%fp-4], %g1
	call	%g1, 0
	 nop
	st	%g0, [%fp-12]
.LL55:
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
	be	.LL57
	 nop
! 149 "/media/nehak/work/1_Research/SparcV8_model.git/compiler/include/ajit_mt_irc.h" 1
	ta 0
! 0 "" 2
.LL57:
	restore
	jmp	%o7+8
	 nop
	.size	ajit_generic_interrupt_handler, .-ajit_generic_interrupt_handler
	.local	omp_team
	.common	omp_team,424,4
	.local	omp_threads
	.common	omp_threads,2576,4
	.local	omp_go
	.common	omp_go,16,4
	.local	omp_core_online
	.common	omp_core_online,16,4
	.section	".data"
	.align 4
	.type	omp_num_procs, #object
	.size	omp_num_procs, 4
omp_num_procs:
	.long	1
	.local	omp_critical_lock
	.common	omp_critical_lock,4,4
	.local	omp_atomic_lock
	.common	omp_atomic_lock,4,4
	.section	".text"
	.align 4
	.type	omp_this_thread, #function
	.proc	0110
omp_this_thread:
	save	%sp, -96, %sp
	call	this_core_id, 0
	 nop
	mov	%o0, %g1
	smul	%g1, 644, %g2
	sethi	%hi(omp_threads), %g1
	or	%g1, %lo(omp_threads), %g1
	add	%g2, %g1, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_this_thread, .-omp_this_thread
	.align 4
	.type	omp_read, #function
	.proc	04
omp_read:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_read, .-omp_read
	.align 4
	.type	omp_in_shared_team, #function
	.proc	04
omp_in_shared_team:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	ld	[%g1], %g1
	cmp	%g1, 0
	be	.LL63
	 nop
	ld	[%fp+68], %g1
	ld	[%g1+12], %g1
	cmp	%g1, 0
	bne	.LL63
	 nop
	mov	1, %g1
	b	.LL64
	 nop
.LL63:
	mov	0, %g1
.LL64:
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_in_shared_team, .-omp_in_shared_team
	.align 4
	.type	omp_current_team_size, #function
	.proc	016
omp_current_team_size:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %o0
	call	omp_in_shared_team, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	be	.LL67
	 nop
	ld	[%fp+68], %g1
	ld	[%g1+8], %g1
	b	.LL68
	 nop
.LL67:
	mov	1, %g1
.LL68:
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_current_team_size, .-omp_current_team_size
	.align 4
	.type	omp_current_thread_num, #function
	.proc	016
omp_current_thread_num:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %o0
	call	omp_in_shared_team, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	be	.LL71
	 nop
	ld	[%fp+68], %g1
	ld	[%g1+4], %g1
	b	.LL72
	 nop
.LL71:
	mov	0, %g1
.LL72:
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_current_thread_num, .-omp_current_thread_num
	.align 4
	.type	omp_halt_this_core, #function
	.proc	020
omp_halt_this_core:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+68], %g1
	ld	[%fp+72], %g2
! 225 "/media/nehak/work/1_Research/SparcV8_model.git/compiler/sparc_common_routines/omp.h" 1
	mov %g1, %o0
	mov %g2, %o1
	ta 0
! 0 "" 2
.LL75:
	b	.LL75
	 nop
	.size	omp_halt_this_core, .-omp_halt_this_core
	.align 4
	.type	omp_stop_workers, #function
	.proc	020
omp_stop_workers:
	save	%sp, -104, %sp
	mov	1, %g1
	st	%g1, [%fp-4]
	b	.LL78
	 nop
.LL79:
	ld	[%fp-4], %g1
	sethi	%hi(omp_go), %g2
	or	%g2, %lo(omp_go), %g2
	sll	%g1, 2, %g1
	mov	2, %g3
	st	%g3, [%g2+%g1]
	ld	[%fp-4], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-4]
.LL78:
	sethi	%hi(omp_num_procs), %g1
	or	%g1, %lo(omp_num_procs), %g1
	ld	[%g1], %g1
	ld	[%fp-4], %g2
	cmp	%g2, %g1
	blu	.LL79
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	omp_stop_workers, .-omp_stop_workers
	.align 4
	.type	omp_fatal, #function
	.proc	020
omp_fatal:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	call	omp_stop_workers, 0
	 nop
	ld	[%fp+68], %o0
	mov	0, %o1
	call	omp_halt_this_core, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	omp_fatal, .-omp_fatal
	.align 4
	.type	omp_barrier, #function
	.proc	020
omp_barrier:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %o0
	call	omp_current_team_size, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, 1
	bleu	.LL88
	 nop
.LL84:
	sethi	%hi(omp_team+36), %g1
	or	%g1, %lo(omp_team+36), %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	sethi	%hi(omp_team+28), %g1
	or	%g1, %lo(omp_team+28), %o0
	mov	1, %o1
	call	atomic_fetch_and_add, 0
	 nop
	mov	%o0, %g2
	ld	[%fp-8], %g1
	add	%g1, -1, %g1
	cmp	%g2, %g1
	bne	.LL86
	 nop
	sethi	%hi(omp_team), %g1
	or	%g1, %lo(omp_team), %g1
	st	%g0, [%g1+32]
	call	memory_fence, 0
	 nop
	ld	[%fp-4], %g1
	add	%g1, 1, %g2
	sethi	%hi(omp_team), %g1
	or	%g1, %lo(omp_team), %g1
	st	%g2, [%g1+36]
	b	.LL87
	 nop
.LL86:
	sethi	%hi(omp_team+36), %g1
	or	%g1, %lo(omp_team+36), %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g2
	ld	[%fp-4], %g1
	cmp	%g2, %g1
	be	.LL86
	 nop
	b	.LL87
	 nop
.LL88:
	nop
.LL87:
	restore
	jmp	%o7+8
	 nop
	.size	omp_barrier, .-omp_barrier
	.align 4
	.type	omp_context, #function
	.proc	0110
omp_context:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	add	%g1, 32, %g2
	ld	[%fp+68], %g1
	ld	[%g1+12], %g1
	sll	%g1, 2, %g1
	sll	%g1, 2, %g3
	add	%g1, %g3, %g1
	add	%g2, %g1, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_context, .-omp_context
	.align 4
	.type	omp_current_work_share, #function
	.proc	0110
omp_current_work_share:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %o0
	call	omp_in_shared_team, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	be	.LL92
	 nop
	ld	[%fp+68], %o0
	call	omp_context, 0
	 nop
	mov	%o0, %g1
	ld	[%g1], %g1
	and	%g1, 7, %g2
	mov	%g2, %g1
	add	%g1, %g1, %g1
	add	%g1, %g2, %g1
	sll	%g1, 4, %g1
	mov	%g1, %g2
	sethi	%hi(omp_team+40), %g1
	or	%g1, %lo(omp_team+40), %g1
	add	%g2, %g1, %g1
	b	.LL93
	 nop
.LL92:
	ld	[%fp+68], %g1
	add	%g1, 212, %g3
	ld	[%fp+68], %g1
	ld	[%g1+12], %g2
	mov	%g2, %g1
	add	%g1, %g1, %g1
	add	%g1, %g2, %g1
	sll	%g1, 4, %g1
	add	%g3, %g1, %g1
.LL93:
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_current_work_share, .-omp_current_work_share
	.align 4
	.type	omp_enter_work_share, #function
	.proc	0110
omp_enter_work_share:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+68], %o0
	call	omp_context, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-12]
	ld	[%fp-12], %g1
	ld	[%g1], %g1
	add	%g1, 1, %g2
	ld	[%fp-12], %g1
	st	%g2, [%g1]
	ld	[%fp-12], %g1
	st	%g0, [%g1+4]
	ld	[%fp-12], %g1
	st	%g0, [%g1+8]
	ld	[%fp+68], %o0
	call	omp_current_work_share, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-8]
	ld	[%fp+68], %o0
	call	omp_in_shared_team, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL96
	 nop
	ld	[%fp-8], %g1
	mov	%g1, %o0
	call	acquire_mutex_using_swap, 0
	 nop
	ld	[%fp+72], %g1
	mov	1, %g2
	st	%g2, [%g1]
	ld	[%fp-8], %g1
	b	.LL97
	 nop
.LL96:
	ld	[%fp-12], %g1
	ld	[%g1], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-4]
	b	.LL103
	 nop
.LL105:
	nop
.LL103:
	ld	[%fp-8], %g1
	mov	%g1, %o0
	call	acquire_mutex_using_swap, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 4, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g2
	ld	[%fp-4], %g1
	cmp	%g2, %g1
	bne	.LL98
	 nop
	ld	[%fp+72], %g1
	st	%g0, [%g1]
	ld	[%fp-8], %g1
	b	.LL97
	 nop
.LL98:
	ld	[%fp-8], %g1
	add	%g1, 4, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	be	.LL99
	 nop
	ld	[%fp-8], %g1
	add	%g1, 8, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g2
	ld	[%fp+68], %g1
	ld	[%g1+8], %g1
	cmp	%g2, %g1
	bne	.LL100
	 nop
.LL99:
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	st	%g2, [%g1+4]
	ld	[%fp-8], %g1
	st	%g0, [%g1+8]
	ld	[%fp+72], %g1
	mov	1, %g2
	st	%g2, [%g1]
	ld	[%fp-8], %g1
	b	.LL97
	 nop
.LL100:
	ld	[%fp-8], %g1
	mov	%g1, %o0
	call	release_mutex_using_swap, 0
	 nop
.LL102:
	ld	[%fp-8], %g1
	add	%g1, 4, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g2
	ld	[%fp-4], %g1
	cmp	%g2, %g1
	be	.LL105
	 nop
	ld	[%fp-8], %g1
	add	%g1, 8, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g2
	ld	[%fp+68], %g1
	ld	[%g1+8], %g1
	cmp	%g2, %g1
	bne	.LL102
	 nop
	b	.LL103
	 nop
.LL97:
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_enter_work_share, .-omp_enter_work_share
	.align 4
	.type	omp_release_ordered_turn, #function
	.proc	020
omp_release_ordered_turn:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+68], %g1
	ld	[%g1+8], %g1
	cmp	%g1, 0
	be	.LL109
	 nop
.LL108:
	ld	[%fp+72], %g1
	add	%g1, 40, %g1
	mov	%g1, %o0
	call	omp_read, 0
	 nop
	mov	%o0, %g2
	ld	[%fp+68], %g1
	ld	[%g1+12], %g1
	cmp	%g2, %g1
	bne	.LL108
	 nop
	call	memory_fence, 0
	 nop
	ld	[%fp+68], %g1
	ld	[%g1+16], %g2
	ld	[%fp+72], %g1
	st	%g2, [%g1+40]
	ld	[%fp+68], %g1
	st	%g0, [%g1+8]
.LL109:
	restore
	jmp	%o7+8
	 nop
	.size	omp_release_ordered_turn, .-omp_release_ordered_turn
	.align 4
	.type	omp_leave_work_share, #function
	.proc	020
omp_leave_work_share:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %o0
	call	omp_current_work_share, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp+68], %o0
	call	omp_context, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %o0
	ld	[%fp-4], %o1
	call	omp_release_ordered_turn, 0
	 nop
	ld	[%fp+68], %o0
	call	omp_in_shared_team, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	be	.LL112
	 nop
	ld	[%fp-4], %g1
	mov	%g1, %o0
	call	acquire_mutex_using_swap, 0
	 nop
	ld	[%fp-4], %g1
	add	%g1, 8, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	add	%g1, 1, %g2
	ld	[%fp-4], %g1
	st	%g2, [%g1+8]
	ld	[%fp-4], %g1
	mov	%g1, %o0
	call	release_mutex_using_swap, 0
	 nop
.LL112:
	restore
	jmp	%o7+8
	 nop
	.size	omp_leave_work_share, .-omp_leave_work_share
	.align 4
	.type	omp_fill_in_loop, #function
	.proc	020
omp_fill_in_loop:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	st	%i3, [%fp+80]
	st	%i4, [%fp+84]
	st	%i5, [%fp+88]
	ld	[%fp+72], %g1
	cmp	%g1, 4
	bne	.LL114
	 nop
	mov	1, %g1
	st	%g1, [%fp+72]
.LL114:
	ld	[%fp+72], %g1
	cmp	%g1, 1
	be	.LL115
	 nop
	ld	[%fp+88], %g1
	cmp	%g1, 0
	bg	.LL115
	 nop
	mov	1, %g1
	st	%g1, [%fp+88]
.LL115:
	ld	[%fp+68], %g1
	ld	[%fp+72], %g2
	st	%g2, [%g1+12]
	ld	[%fp+68], %g1
	ld	[%fp+76], %g2
	st	%g2, [%g1+32]
	ld	[%fp+68], %g1
	ld	[%fp+76], %g2
	st	%g2, [%g1+16]
	ld	[%fp+68], %g1
	ld	[%fp+80], %g2
	st	%g2, [%g1+20]
	ld	[%fp+68], %g1
	ld	[%fp+84], %g2
	st	%g2, [%g1+24]
	ld	[%fp+68], %g1
	ld	[%fp+88], %g2
	st	%g2, [%g1+28]
	ld	[%fp+68], %g1
	ld	[%fp+92], %g2
	st	%g2, [%g1+36]
	ld	[%fp+68], %g1
	ld	[%fp+76], %g2
	st	%g2, [%g1+40]
	restore
	jmp	%o7+8
	 nop
	.size	omp_fill_in_loop, .-omp_fill_in_loop
	.align 4
	.type	omp_iterations_between, #function
	.proc	04
omp_iterations_between:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	ld	[%fp+76], %g1
	cmp	%g1, 0
	ble	.LL118
	 nop
	ld	[%fp+72], %g2
	ld	[%fp+68], %g1
	sub	%g2, %g1, %g2
	ld	[%fp+76], %g1
	add	%g2, %g1, %g1
	add	%g1, -1, %g1
	sra	%g1, 31, %g2
	wr	%g2, 0, %y
	ld	[%fp+76], %g2
	nop
	nop
	sdiv	%g1, %g2, %g1
	b	.LL119
	 nop
.LL118:
	ld	[%fp+68], %g2
	ld	[%fp+72], %g1
	sub	%g2, %g1, %g2
	ld	[%fp+76], %g1
	sub	%g2, %g1, %g1
	add	%g1, -1, %g2
	ld	[%fp+76], %g1
	sub	%g0, %g1, %g1
	sra	%g2, 31, %g3
	wr	%g3, 0, %y
	nop
	nop
	nop
	sdiv	%g2, %g1, %g1
.LL119:
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_iterations_between, .-omp_iterations_between
	.align 4
	.type	omp_take_static_chunk, #function
	.proc	04
omp_take_static_chunk:
	save	%sp, -144, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	st	%i3, [%fp+80]
	ld	[%fp+68], %o0
	call	omp_context, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-48]
	ld	[%fp+72], %g1
	add	%g1, 32, %g1
	mov	%g1, %o0
	call	omp_read, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-44]
	ld	[%fp+72], %g1
	add	%g1, 20, %g1
	mov	%g1, %o0
	call	omp_read, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-40]
	ld	[%fp+72], %g1
	add	%g1, 24, %g1
	mov	%g1, %o0
	call	omp_read, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-36]
	ld	[%fp+72], %g1
	add	%g1, 28, %g1
	mov	%g1, %o0
	call	omp_read, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-32]
	ld	[%fp-44], %o0
	ld	[%fp-40], %o1
	ld	[%fp-36], %o2
	call	omp_iterations_between, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-28]
	ld	[%fp+68], %o0
	call	omp_current_thread_num, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-24]
	ld	[%fp+68], %o0
	call	omp_current_team_size, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-20]
	ld	[%fp-32], %g1
	cmp	%g1, 0
	bg	.LL122
	 nop
	ld	[%fp-28], %g1
	sra	%g1, 31, %g2
	wr	%g2, 0, %y
	ld	[%fp-20], %g2
	nop
	nop
	sdiv	%g1, %g2, %g1
	st	%g1, [%fp-8]
	ld	[%fp-28], %g1
	sra	%g1, 31, %g2
	wr	%g2, 0, %y
	ld	[%fp-20], %g2
	nop
	nop
	sdiv	%g1, %g2, %g3
	ld	[%fp-20], %g2
	smul	%g3, %g2, %g2
	sub	%g1, %g2, %g1
	st	%g1, [%fp-4]
	ld	[%fp-48], %g1
	ld	[%g1+4], %g1
	cmp	%g1, 0
	be	.LL123
	 nop
	mov	0, %g1
	b	.LL124
	 nop
.LL123:
	ld	[%fp-24], %g2
	ld	[%fp-4], %g1
	cmp	%g2, %g1
	bge	.LL125
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	st	%g0, [%fp-4]
.LL125:
	ld	[%fp-8], %g2
	ld	[%fp-24], %g1
	smul	%g2, %g1, %g2
	ld	[%fp-4], %g1
	add	%g2, %g1, %g1
	st	%g1, [%fp-16]
	ld	[%fp-16], %g2
	ld	[%fp-8], %g1
	add	%g2, %g1, %g1
	st	%g1, [%fp-12]
	b	.LL126
	 nop
.LL122:
	ld	[%fp-48], %g1
	ld	[%g1+4], %g2
	ld	[%fp-20], %g1
	smul	%g2, %g1, %g2
	ld	[%fp-24], %g1
	add	%g2, %g1, %g2
	ld	[%fp-32], %g1
	smul	%g2, %g1, %g1
	st	%g1, [%fp-16]
	ld	[%fp-16], %g2
	ld	[%fp-32], %g1
	add	%g2, %g1, %g1
	st	%g1, [%fp-12]
.LL126:
	ld	[%fp-48], %g1
	ld	[%g1+4], %g1
	add	%g1, 1, %g2
	ld	[%fp-48], %g1
	st	%g2, [%g1+4]
	ld	[%fp-16], %g2
	ld	[%fp-28], %g1
	cmp	%g2, %g1
	bl	.LL127
	 nop
	mov	0, %g1
	b	.LL124
	 nop
.LL127:
	ld	[%fp-16], %g2
	ld	[%fp-36], %g1
	smul	%g2, %g1, %g2
	ld	[%fp-44], %g1
	add	%g2, %g1, %g2
	ld	[%fp+76], %g1
	st	%g2, [%g1]
	ld	[%fp-12], %g2
	ld	[%fp-28], %g1
	cmp	%g2, %g1
	bge	.LL128
	 nop
	ld	[%fp-12], %g2
	ld	[%fp-36], %g1
	smul	%g2, %g1, %g2
	ld	[%fp-44], %g1
	add	%g2, %g1, %g1
	b	.LL129
	 nop
.LL128:
	ld	[%fp-40], %g1
.LL129:
	ld	[%fp+80], %g2
	st	%g1, [%g2]
	mov	1, %g1
.LL124:
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_take_static_chunk, .-omp_take_static_chunk
	.align 4
	.type	omp_take_shared_chunk, #function
	.proc	04
omp_take_shared_chunk:
	save	%sp, -128, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	st	%i3, [%fp+80]
	st	%g0, [%fp-12]
	ld	[%fp+72], %g1
	mov	%g1, %o0
	call	acquire_mutex_using_swap, 0
	 nop
	ld	[%fp+72], %g1
	add	%g1, 16, %g1
	mov	%g1, %o0
	call	omp_read, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-32]
	ld	[%fp+72], %g1
	add	%g1, 20, %g1
	mov	%g1, %o0
	call	omp_read, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-28]
	ld	[%fp+72], %g1
	add	%g1, 24, %g1
	mov	%g1, %o0
	call	omp_read, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-24]
	ld	[%fp+72], %g1
	add	%g1, 28, %g1
	mov	%g1, %o0
	call	omp_read, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-20]
	ld	[%fp-32], %o0
	ld	[%fp-28], %o1
	ld	[%fp-24], %o2
	call	omp_iterations_between, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-16]
	ld	[%fp-16], %g1
	cmp	%g1, 0
	ble	.LL132
	 nop
	ld	[%fp+72], %g1
	add	%g1, 12, %g1
	mov	%g1, %o0
	call	omp_read, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 3
	bne	.LL133
	 nop
	ld	[%fp+68], %o0
	call	omp_current_team_size, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-8]
	ld	[%fp-16], %g2
	ld	[%fp-8], %g1
	add	%g2, %g1, %g1
	add	%g1, -1, %g1
	sra	%g1, 31, %g2
	wr	%g2, 0, %y
	ld	[%fp-8], %g2
	nop
	nop
	sdiv	%g1, %g2, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g2
	ld	[%fp-20], %g1
	cmp	%g2, %g1
	ble	.LL133
	 nop
	ld	[%fp-4], %g1
	st	%g1, [%fp-20]
.LL133:
	ld	[%fp+76], %g1
	ld	[%fp-32], %g2
	st	%g2, [%g1]
	ld	[%fp-20], %g2
	ld	[%fp-16], %g1
	cmp	%g2, %g1
	bge	.LL134
	 nop
	ld	[%fp-20], %g2
	ld	[%fp-24], %g1
	smul	%g2, %g1, %g2
	ld	[%fp-32], %g1
	add	%g2, %g1, %g1
	b	.LL135
	 nop
.LL134:
	ld	[%fp-28], %g1
.LL135:
	ld	[%fp+80], %g2
	st	%g1, [%g2]
	ld	[%fp+80], %g1
	ld	[%g1], %g2
	ld	[%fp+72], %g1
	st	%g2, [%g1+16]
	mov	1, %g1
	st	%g1, [%fp-12]
.LL132:
	ld	[%fp+72], %g1
	mov	%g1, %o0
	call	release_mutex_using_swap, 0
	 nop
	ld	[%fp-12], %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_take_shared_chunk, .-omp_take_shared_chunk
	.align 4
	.type	omp_take_chunk, #function
	.proc	04
omp_take_chunk:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	ld	[%fp+68], %o0
	call	omp_current_work_share, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-12]
	ld	[%fp+68], %o0
	call	omp_context, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %o0
	ld	[%fp-12], %o1
	call	omp_release_ordered_turn, 0
	 nop
	ld	[%fp-12], %g1
	add	%g1, 12, %g1
	mov	%g1, %o0
	call	omp_read, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 1
	bne	.LL138
	 nop
	ld	[%fp+68], %o0
	ld	[%fp-12], %o1
	ld	[%fp+72], %o2
	ld	[%fp+76], %o3
	call	omp_take_static_chunk, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	b	.LL139
	 nop
.LL138:
	ld	[%fp+68], %o0
	ld	[%fp-12], %o1
	ld	[%fp+72], %o2
	ld	[%fp+76], %o3
	call	omp_take_shared_chunk, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
.LL139:
	ld	[%fp-4], %g1
	cmp	%g1, 0
	be	.LL140
	 nop
	ld	[%fp-12], %g1
	add	%g1, 36, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	be	.LL140
	 nop
	ld	[%fp-8], %g1
	mov	1, %g2
	st	%g2, [%g1+8]
	ld	[%fp+72], %g1
	ld	[%g1], %g2
	ld	[%fp-8], %g1
	st	%g2, [%g1+12]
	ld	[%fp+76], %g1
	ld	[%g1], %g2
	ld	[%fp-8], %g1
	st	%g2, [%g1+16]
.LL140:
	ld	[%fp-4], %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_take_chunk, .-omp_take_chunk
	.align 4
	.type	omp_start_loop, #function
	.proc	04
omp_start_loop:
	save	%sp, -120, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	st	%i3, [%fp+80]
	st	%i4, [%fp+84]
	st	%i5, [%fp+88]
	call	omp_this_thread, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-8]
	add	%fp, -12, %g1
	ld	[%fp-8], %o0
	mov	%g1, %o1
	call	omp_enter_work_share, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-12], %g1
	cmp	%g1, 0
	be	.LL143
	 nop
	ld	[%fp+68], %g1
	ld	[%fp+72], %g2
	st	%g2, [%sp+92]
	ld	[%fp-4], %o0
	mov	%g1, %o1
	ld	[%fp+76], %o2
	ld	[%fp+80], %o3
	ld	[%fp+84], %o4
	ld	[%fp+88], %o5
	call	omp_fill_in_loop, 0
	 nop
.LL143:
	ld	[%fp-4], %g1
	mov	%g1, %o0
	call	release_mutex_using_swap, 0
	 nop
	ld	[%fp-8], %o0
	ld	[%fp+92], %o1
	ld	[%fp+96], %o2
	call	omp_take_chunk, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_start_loop, .-omp_start_loop
	.align 4
	.type	omp_next_chunk, #function
	.proc	04
omp_next_chunk:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	call	omp_this_thread, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %o0
	ld	[%fp+68], %o1
	ld	[%fp+72], %o2
	call	omp_take_chunk, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_next_chunk, .-omp_next_chunk
	.align 4
	.type	omp_start_region, #function
	.proc	020
omp_start_region:
	save	%sp, -128, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	st	%i3, [%fp+80]
	st	%i4, [%fp+84]
	st	%i5, [%fp+88]
	call	omp_this_thread, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-16]
	ld	[%fp+76], %g1
	cmp	%g1, 0
	bne	.LL148
	 nop
	ld	[%fp-16], %g1
	ld	[%g1+20], %g1
	b	.LL149
	 nop
.LL148:
	ld	[%fp+76], %g1
.LL149:
	st	%g1, [%fp-8]
	sethi	%hi(omp_num_procs), %g1
	or	%g1, %lo(omp_num_procs), %g1
	ld	[%g1], %g1
	ld	[%fp-8], %g2
	cmp	%g2, %g1
	bleu	.LL150
	 nop
	sethi	%hi(omp_num_procs), %g1
	or	%g1, %lo(omp_num_procs), %g1
	ld	[%g1], %g1
	st	%g1, [%fp-8]
.LL150:
	ld	[%fp-8], %g1
	cmp	%g1, 1
	bleu	.LL151
	 nop
	ld	[%fp-16], %g1
	ld	[%g1+16], %g1
	cmp	%g1, 0
	be	.LL152
	 nop
.LL151:
	ld	[%fp-16], %g1
	ld	[%g1+12], %g1
	cmp	%g1, 8
	bne	.LL153
	 nop
	sethi	%hi(-1160715264), %g1
	or	%g1, 369, %o0
	call	omp_fatal, 0
	 nop
.LL153:
	ld	[%fp-16], %g1
	ld	[%g1+12], %g1
	add	%g1, 1, %g2
	ld	[%fp-16], %g1
	st	%g2, [%g1+12]
	ld	[%fp-16], %g1
	ld	[%g1+16], %g1
	add	%g1, 1, %g2
	ld	[%fp-16], %g1
	st	%g2, [%g1+16]
	ld	[%fp-16], %o0
	call	omp_context, 0
	 nop
	mov	%o0, %g1
	mov	-1, %g2
	st	%g2, [%g1]
	ld	[%fp+80], %g1
	cmp	%g1, 0
	be	.LL162
	 nop
	add	%fp, -20, %g1
	ld	[%fp-16], %o0
	mov	%g1, %o1
	call	omp_enter_work_share, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp+84], %g1
	st	%g0, [%sp+92]
	ld	[%fp-4], %o0
	mov	%g1, %o1
	ld	[%fp+88], %o2
	ld	[%fp+92], %o3
	ld	[%fp+96], %o4
	ld	[%fp+100], %o5
	call	omp_fill_in_loop, 0
	 nop
	ld	[%fp-4], %g1
	mov	%g1, %o0
	call	release_mutex_using_swap, 0
	 nop
	b	.LL161
	 nop
.LL152:
	sethi	%hi(omp_team), %g1
	or	%g1, %lo(omp_team), %g1
	ld	[%fp+68], %g2
	st	%g2, [%g1]
	sethi	%hi(omp_team), %g1
	or	%g1, %lo(omp_team), %g1
	ld	[%fp+72], %g2
	st	%g2, [%g1+4]
	sethi	%hi(omp_team), %g1
	or	%g1, %lo(omp_team), %g1
	ld	[%fp-8], %g2
	st	%g2, [%g1+8]
	ld	[%fp-16], %g1
	ld	[%g1+20], %g2
	sethi	%hi(omp_team), %g1
	or	%g1, %lo(omp_team), %g1
	st	%g2, [%g1+16]
	ld	[%fp-16], %g1
	ld	[%g1+24], %g2
	sethi	%hi(omp_team), %g1
	or	%g1, %lo(omp_team), %g1
	st	%g2, [%g1+20]
	ld	[%fp-16], %g1
	ld	[%g1+28], %g2
	sethi	%hi(omp_team), %g1
	or	%g1, %lo(omp_team), %g1
	st	%g2, [%g1+24]
	st	%g0, [%fp-12]
	b	.LL156
	 nop
.LL157:
	ld	[%fp-12], %g2
	sethi	%hi(omp_team), %g1
	or	%g1, %lo(omp_team), %g3
	mov	%g2, %g1
	add	%g1, %g1, %g1
	add	%g1, %g2, %g1
	sll	%g1, 4, %g1
	add	%g3, %g1, %g1
	st	%g0, [%g1+44]
	ld	[%fp-12], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-12]
.LL156:
	ld	[%fp-12], %g1
	cmp	%g1, 7
	bleu	.LL157
	 nop
	sethi	%hi(omp_team), %g1
	or	%g1, %lo(omp_team), %g1
	mov	-1, %g2
	st	%g2, [%g1+12]
	ld	[%fp+80], %g1
	cmp	%g1, 0
	be	.LL158
	 nop
	ld	[%fp+84], %g1
	st	%g0, [%sp+92]
	sethi	%hi(omp_team+40), %g2
	or	%g2, %lo(omp_team+40), %o0
	mov	%g1, %o1
	ld	[%fp+88], %o2
	ld	[%fp+92], %o3
	ld	[%fp+96], %o4
	ld	[%fp+100], %o5
	call	omp_fill_in_loop, 0
	 nop
	sethi	%hi(omp_team), %g1
	or	%g1, %lo(omp_team), %g1
	mov	1, %g2
	st	%g2, [%g1+44]
	sethi	%hi(omp_team), %g1
	or	%g1, %lo(omp_team), %g1
	st	%g0, [%g1+48]
	sethi	%hi(omp_team), %g1
	or	%g1, %lo(omp_team), %g1
	st	%g0, [%g1+12]
.LL158:
	ld	[%fp-16], %g1
	mov	1, %g2
	st	%g2, [%g1]
	ld	[%fp-16], %g1
	st	%g0, [%g1+4]
	ld	[%fp-16], %g1
	ld	[%fp-8], %g2
	st	%g2, [%g1+8]
	ld	[%fp-16], %g1
	mov	1, %g2
	st	%g2, [%g1+16]
	sethi	%hi(omp_team), %g1
	or	%g1, %lo(omp_team), %g1
	ld	[%g1+12], %g2
	ld	[%fp-16], %g1
	st	%g2, [%g1+32]
	ld	[%fp-16], %g1
	st	%g0, [%g1+36]
	ld	[%fp-16], %g1
	st	%g0, [%g1+40]
	call	memory_fence, 0
	 nop
	mov	1, %g1
	st	%g1, [%fp-12]
	b	.LL159
	 nop
.LL160:
	ld	[%fp-12], %g1
	sethi	%hi(omp_go), %g2
	or	%g2, %lo(omp_go), %g2
	sll	%g1, 2, %g1
	mov	1, %g3
	st	%g3, [%g2+%g1]
	ld	[%fp-12], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-12]
.LL159:
	ld	[%fp-12], %g2
	ld	[%fp-8], %g1
	cmp	%g2, %g1
	blu	.LL160
	 nop
	b	.LL161
	 nop
.LL162:
	nop
.LL161:
	restore
	jmp	%o7+8
	 nop
	.size	omp_start_region, .-omp_start_region
	.align 4
	.type	omp_worker_loop, #function
	.proc	020
omp_worker_loop:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	smul	%g1, 644, %g2
	sethi	%hi(omp_threads), %g1
	or	%g1, %lo(omp_threads), %g1
	add	%g2, %g1, %g1
	st	%g1, [%fp-8]
.LL164:
	ld	[%fp+68], %g1
	sll	%g1, 2, %g2
	sethi	%hi(omp_go), %g1
	or	%g1, %lo(omp_go), %g1
	add	%g2, %g1, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	cmp	%g1, 0
	be	.LL164
	 nop
	ld	[%fp+68], %g1
	sethi	%hi(omp_go), %g2
	or	%g2, %lo(omp_go), %g2
	sll	%g1, 2, %g1
	st	%g0, [%g2+%g1]
	ld	[%fp-4], %g1
	cmp	%g1, 2
	bne	.LL165
	 nop
	mov	1, %o0
	mov	0, %o1
	call	omp_halt_this_core, 0
	 nop
.LL165:
	ld	[%fp-8], %g1
	mov	1, %g2
	st	%g2, [%g1]
	ld	[%fp-8], %g1
	ld	[%fp+68], %g2
	st	%g2, [%g1+4]
	sethi	%hi(omp_team+8), %g1
	or	%g1, %lo(omp_team+8), %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g2
	ld	[%fp-8], %g1
	st	%g2, [%g1+8]
	ld	[%fp-8], %g1
	st	%g0, [%g1+12]
	ld	[%fp-8], %g1
	mov	1, %g2
	st	%g2, [%g1+16]
	sethi	%hi(omp_team+16), %g1
	or	%g1, %lo(omp_team+16), %o0
	call	omp_read, 0
	 nop
	mov	%o0, %g2
	ld	[%fp-8], %g1
	st	%g2, [%g1+20]
	sethi	%hi(omp_team+20), %g1
	or	%g1, %lo(omp_team+20), %o0
	call	omp_read, 0
	 nop
	mov	%o0, %g2
	ld	[%fp-8], %g1
	st	%g2, [%g1+24]
	sethi	%hi(omp_team+24), %g1
	or	%g1, %lo(omp_team+24), %o0
	call	omp_read, 0
	 nop
	mov	%o0, %g2
	ld	[%fp-8], %g1
	st	%g2, [%g1+28]
	sethi	%hi(omp_team+12), %g1
	or	%g1, %lo(omp_team+12), %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g2
	ld	[%fp-8], %g1
	st	%g2, [%g1+32]
	ld	[%fp-8], %g1
	st	%g0, [%g1+36]
	ld	[%fp-8], %g1
	st	%g0, [%g1+40]
	sethi	%hi(omp_team), %g1
	or	%g1, %lo(omp_team), %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %l0
	sethi	%hi(omp_team+4), %g1
	or	%g1, %lo(omp_team+4), %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %o0
	call	%l0, 0
	 nop
	ld	[%fp-8], %o0
	call	omp_barrier, 0
	 nop
	ld	[%fp-8], %g1
	st	%g0, [%g1]
	b	.LL164
	 nop
	.size	omp_worker_loop, .-omp_worker_loop
	.align 4
	.global GOMP_parallel_start
	.type	GOMP_parallel_start, #function
	.proc	020
GOMP_parallel_start:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	st	%g0, [%sp+92]
	mov	1, %g1
	st	%g1, [%sp+96]
	st	%g0, [%sp+100]
	ld	[%fp+68], %o0
	ld	[%fp+72], %o1
	ld	[%fp+76], %o2
	mov	0, %o3
	mov	1, %o4
	mov	0, %o5
	call	omp_start_region, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_parallel_start, .-GOMP_parallel_start
	.align 4
	.global GOMP_parallel_end
	.type	GOMP_parallel_end, #function
	.proc	020
GOMP_parallel_end:
	save	%sp, -104, %sp
	call	omp_this_thread, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	ld	[%g1+12], %g1
	cmp	%g1, 0
	be	.LL170
	 nop
	ld	[%fp-4], %g1
	ld	[%g1+12], %g1
	add	%g1, -1, %g2
	ld	[%fp-4], %g1
	st	%g2, [%g1+12]
	ld	[%fp-4], %g1
	ld	[%g1+16], %g1
	add	%g1, -1, %g2
	ld	[%fp-4], %g1
	st	%g2, [%g1+16]
	b	.LL172
	 nop
.LL170:
	ld	[%fp-4], %o0
	call	omp_barrier, 0
	 nop
	ld	[%fp-4], %g1
	st	%g0, [%g1]
	ld	[%fp-4], %g1
	mov	1, %g2
	st	%g2, [%g1+8]
	ld	[%fp-4], %g1
	st	%g0, [%g1+16]
.LL172:
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_parallel_end, .-GOMP_parallel_end
	.align 4
	.global GOMP_barrier
	.type	GOMP_barrier, #function
	.proc	020
GOMP_barrier:
	save	%sp, -96, %sp
	call	omp_this_thread, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %o0
	call	omp_barrier, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_barrier, .-GOMP_barrier
	.align 4
	.global GOMP_critical_start
	.type	GOMP_critical_start, #function
	.proc	020
GOMP_critical_start:
	save	%sp, -96, %sp
	sethi	%hi(omp_critical_lock), %g1
	or	%g1, %lo(omp_critical_lock), %g1
	mov	%g1, %o0
	call	acquire_mutex_using_swap, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_critical_start, .-GOMP_critical_start
	.align 4
	.global GOMP_critical_end
	.type	GOMP_critical_end, #function
	.proc	020
GOMP_critical_end:
	save	%sp, -96, %sp
	sethi	%hi(omp_critical_lock), %g1
	or	%g1, %lo(omp_critical_lock), %g1
	mov	%g1, %o0
	call	release_mutex_using_swap, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_critical_end, .-GOMP_critical_end
	.align 4
	.global GOMP_critical_name_start
	.type	GOMP_critical_name_start, #function
	.proc	020
GOMP_critical_name_start:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	mov	%g1, %o0
	call	acquire_mutex_using_swap, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_critical_name_start, .-GOMP_critical_name_start
	.align 4
	.global GOMP_critical_name_end
	.type	GOMP_critical_name_end, #function
	.proc	020
GOMP_critical_name_end:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	mov	%g1, %o0
	call	release_mutex_using_swap, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_critical_name_end, .-GOMP_critical_name_end
	.align 4
	.global GOMP_atomic_start
	.type	GOMP_atomic_start, #function
	.proc	020
GOMP_atomic_start:
	save	%sp, -96, %sp
	sethi	%hi(omp_atomic_lock), %g1
	or	%g1, %lo(omp_atomic_lock), %g1
	mov	%g1, %o0
	call	acquire_mutex_using_swap, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_atomic_start, .-GOMP_atomic_start
	.align 4
	.global GOMP_atomic_end
	.type	GOMP_atomic_end, #function
	.proc	020
GOMP_atomic_end:
	save	%sp, -96, %sp
	sethi	%hi(omp_atomic_lock), %g1
	or	%g1, %lo(omp_atomic_lock), %g1
	mov	%g1, %o0
	call	release_mutex_using_swap, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_atomic_end, .-GOMP_atomic_end
	.align 4
	.global GOMP_ordered_start
	.type	GOMP_ordered_start, #function
	.proc	020
GOMP_ordered_start:
	save	%sp, -112, %sp
	call	omp_this_thread, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-12]
	ld	[%fp-12], %o0
	call	omp_context, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %o0
	call	omp_current_work_share, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%g1+8], %g1
	cmp	%g1, 0
	be	.LL190
	 nop
.LL189:
	ld	[%fp-4], %g1
	add	%g1, 40, %g1
	mov	%g1, %o0
	call	omp_read, 0
	 nop
	mov	%o0, %g2
	ld	[%fp-8], %g1
	ld	[%g1+12], %g1
	cmp	%g2, %g1
	bne	.LL189
	 nop
.LL190:
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_ordered_start, .-GOMP_ordered_start
	.align 4
	.global GOMP_ordered_end
	.type	GOMP_ordered_end, #function
	.proc	020
GOMP_ordered_end:
	save	%sp, -96, %sp
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_ordered_end, .-GOMP_ordered_end
	.align 4
	.global GOMP_loop_static_start
	.type	GOMP_loop_static_start, #function
	.proc	00
GOMP_loop_static_start:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	st	%i3, [%fp+80]
	st	%i4, [%fp+84]
	st	%i5, [%fp+88]
	ld	[%fp+84], %g1
	st	%g1, [%sp+92]
	ld	[%fp+88], %g1
	st	%g1, [%sp+96]
	mov	1, %o0
	mov	0, %o1
	ld	[%fp+68], %o2
	ld	[%fp+72], %o3
	ld	[%fp+76], %o4
	ld	[%fp+80], %o5
	call	omp_start_loop, 0
	 nop
	mov	%o0, %g1
	xor	%g1, 0, %g1
	subcc	%g0, %g1, %g0
	addx	%g0, 0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_loop_static_start, .-GOMP_loop_static_start
	.align 4
	.global GOMP_loop_dynamic_start
	.type	GOMP_loop_dynamic_start, #function
	.proc	00
GOMP_loop_dynamic_start:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	st	%i3, [%fp+80]
	st	%i4, [%fp+84]
	st	%i5, [%fp+88]
	ld	[%fp+84], %g1
	st	%g1, [%sp+92]
	ld	[%fp+88], %g1
	st	%g1, [%sp+96]
	mov	2, %o0
	mov	0, %o1
	ld	[%fp+68], %o2
	ld	[%fp+72], %o3
	ld	[%fp+76], %o4
	ld	[%fp+80], %o5
	call	omp_start_loop, 0
	 nop
	mov	%o0, %g1
	xor	%g1, 0, %g1
	subcc	%g0, %g1, %g0
	addx	%g0, 0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_loop_dynamic_start, .-GOMP_loop_dynamic_start
	.align 4
	.global GOMP_loop_guided_start
	.type	GOMP_loop_guided_start, #function
	.proc	00
GOMP_loop_guided_start:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	st	%i3, [%fp+80]
	st	%i4, [%fp+84]
	st	%i5, [%fp+88]
	ld	[%fp+84], %g1
	st	%g1, [%sp+92]
	ld	[%fp+88], %g1
	st	%g1, [%sp+96]
	mov	3, %o0
	mov	0, %o1
	ld	[%fp+68], %o2
	ld	[%fp+72], %o3
	ld	[%fp+76], %o4
	ld	[%fp+80], %o5
	call	omp_start_loop, 0
	 nop
	mov	%o0, %g1
	xor	%g1, 0, %g1
	subcc	%g0, %g1, %g0
	addx	%g0, 0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_loop_guided_start, .-GOMP_loop_guided_start
	.align 4
	.global GOMP_loop_runtime_start
	.type	GOMP_loop_runtime_start, #function
	.proc	00
GOMP_loop_runtime_start:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	st	%i3, [%fp+80]
	st	%i4, [%fp+84]
	call	omp_this_thread, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	ld	[%g1+24], %g1
	mov	%g1, %g2
	ld	[%fp-4], %g1
	ld	[%g1+28], %g1
	ld	[%fp+80], %g3
	st	%g3, [%sp+92]
	ld	[%fp+84], %g3
	st	%g3, [%sp+96]
	mov	%g2, %o0
	mov	0, %o1
	ld	[%fp+68], %o2
	ld	[%fp+72], %o3
	ld	[%fp+76], %o4
	mov	%g1, %o5
	call	omp_start_loop, 0
	 nop
	mov	%o0, %g1
	xor	%g1, 0, %g1
	subcc	%g0, %g1, %g0
	addx	%g0, 0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_loop_runtime_start, .-GOMP_loop_runtime_start
	.align 4
	.global GOMP_loop_ordered_static_start
	.type	GOMP_loop_ordered_static_start, #function
	.proc	00
GOMP_loop_ordered_static_start:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	st	%i3, [%fp+80]
	st	%i4, [%fp+84]
	st	%i5, [%fp+88]
	ld	[%fp+84], %g1
	st	%g1, [%sp+92]
	ld	[%fp+88], %g1
	st	%g1, [%sp+96]
	mov	1, %o0
	mov	1, %o1
	ld	[%fp+68], %o2
	ld	[%fp+72], %o3
	ld	[%fp+76], %o4
	ld	[%fp+80], %o5
	call	omp_start_loop, 0
	 nop
	mov	%o0, %g1
	xor	%g1, 0, %g1
	subcc	%g0, %g1, %g0
	addx	%g0, 0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_loop_ordered_static_start, .-GOMP_loop_ordered_static_start
	.align 4
	.global GOMP_loop_ordered_dynamic_start
	.type	GOMP_loop_ordered_dynamic_start, #function
	.proc	00
GOMP_loop_ordered_dynamic_start:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	st	%i3, [%fp+80]
	st	%i4, [%fp+84]
	st	%i5, [%fp+88]
	ld	[%fp+84], %g1
	st	%g1, [%sp+92]
	ld	[%fp+88], %g1
	st	%g1, [%sp+96]
	mov	2, %o0
	mov	1, %o1
	ld	[%fp+68], %o2
	ld	[%fp+72], %o3
	ld	[%fp+76], %o4
	ld	[%fp+80], %o5
	call	omp_start_loop, 0
	 nop
	mov	%o0, %g1
	xor	%g1, 0, %g1
	subcc	%g0, %g1, %g0
	addx	%g0, 0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_loop_ordered_dynamic_start, .-GOMP_loop_ordered_dynamic_start
	.align 4
	.global GOMP_loop_ordered_guided_start
	.type	GOMP_loop_ordered_guided_start, #function
	.proc	00
GOMP_loop_ordered_guided_start:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	st	%i3, [%fp+80]
	st	%i4, [%fp+84]
	st	%i5, [%fp+88]
	ld	[%fp+84], %g1
	st	%g1, [%sp+92]
	ld	[%fp+88], %g1
	st	%g1, [%sp+96]
	mov	3, %o0
	mov	1, %o1
	ld	[%fp+68], %o2
	ld	[%fp+72], %o3
	ld	[%fp+76], %o4
	ld	[%fp+80], %o5
	call	omp_start_loop, 0
	 nop
	mov	%o0, %g1
	xor	%g1, 0, %g1
	subcc	%g0, %g1, %g0
	addx	%g0, 0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_loop_ordered_guided_start, .-GOMP_loop_ordered_guided_start
	.align 4
	.global GOMP_loop_ordered_runtime_start
	.type	GOMP_loop_ordered_runtime_start, #function
	.proc	00
GOMP_loop_ordered_runtime_start:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	st	%i3, [%fp+80]
	st	%i4, [%fp+84]
	call	omp_this_thread, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	ld	[%g1+24], %g1
	mov	%g1, %g2
	ld	[%fp-4], %g1
	ld	[%g1+28], %g1
	ld	[%fp+80], %g3
	st	%g3, [%sp+92]
	ld	[%fp+84], %g3
	st	%g3, [%sp+96]
	mov	%g2, %o0
	mov	1, %o1
	ld	[%fp+68], %o2
	ld	[%fp+72], %o3
	ld	[%fp+76], %o4
	mov	%g1, %o5
	call	omp_start_loop, 0
	 nop
	mov	%o0, %g1
	xor	%g1, 0, %g1
	subcc	%g0, %g1, %g0
	addx	%g0, 0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_loop_ordered_runtime_start, .-GOMP_loop_ordered_runtime_start
	.align 4
	.global GOMP_loop_static_next
	.type	GOMP_loop_static_next, #function
	.proc	00
GOMP_loop_static_next:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+68], %o0
	ld	[%fp+72], %o1
	call	omp_next_chunk, 0
	 nop
	mov	%o0, %g1
	xor	%g1, 0, %g1
	subcc	%g0, %g1, %g0
	addx	%g0, 0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_loop_static_next, .-GOMP_loop_static_next
	.align 4
	.global GOMP_loop_dynamic_next
	.type	GOMP_loop_dynamic_next, #function
	.proc	00
GOMP_loop_dynamic_next:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+68], %o0
	ld	[%fp+72], %o1
	call	omp_next_chunk, 0
	 nop
	mov	%o0, %g1
	xor	%g1, 0, %g1
	subcc	%g0, %g1, %g0
	addx	%g0, 0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_loop_dynamic_next, .-GOMP_loop_dynamic_next
	.align 4
	.global GOMP_loop_guided_next
	.type	GOMP_loop_guided_next, #function
	.proc	00
GOMP_loop_guided_next:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+68], %o0
	ld	[%fp+72], %o1
	call	omp_next_chunk, 0
	 nop
	mov	%o0, %g1
	xor	%g1, 0, %g1
	subcc	%g0, %g1, %g0
	addx	%g0, 0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_loop_guided_next, .-GOMP_loop_guided_next
	.align 4
	.global GOMP_loop_runtime_next
	.type	GOMP_loop_runtime_next, #function
	.proc	00
GOMP_loop_runtime_next:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+68], %o0
	ld	[%fp+72], %o1
	call	omp_next_chunk, 0
	 nop
	mov	%o0, %g1
	xor	%g1, 0, %g1
	subcc	%g0, %g1, %g0
	addx	%g0, 0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_loop_runtime_next, .-GOMP_loop_runtime_next
	.align 4
	.global GOMP_loop_ordered_static_next
	.type	GOMP_loop_ordered_static_next, #function
	.proc	00
GOMP_loop_ordered_static_next:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+68], %o0
	ld	[%fp+72], %o1
	call	omp_next_chunk, 0
	 nop
	mov	%o0, %g1
	xor	%g1, 0, %g1
	subcc	%g0, %g1, %g0
	addx	%g0, 0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_loop_ordered_static_next, .-GOMP_loop_ordered_static_next
	.align 4
	.global GOMP_loop_ordered_dynamic_next
	.type	GOMP_loop_ordered_dynamic_next, #function
	.proc	00
GOMP_loop_ordered_dynamic_next:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+68], %o0
	ld	[%fp+72], %o1
	call	omp_next_chunk, 0
	 nop
	mov	%o0, %g1
	xor	%g1, 0, %g1
	subcc	%g0, %g1, %g0
	addx	%g0, 0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_loop_ordered_dynamic_next, .-GOMP_loop_ordered_dynamic_next
	.align 4
	.global GOMP_loop_ordered_guided_next
	.type	GOMP_loop_ordered_guided_next, #function
	.proc	00
GOMP_loop_ordered_guided_next:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+68], %o0
	ld	[%fp+72], %o1
	call	omp_next_chunk, 0
	 nop
	mov	%o0, %g1
	xor	%g1, 0, %g1
	subcc	%g0, %g1, %g0
	addx	%g0, 0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_loop_ordered_guided_next, .-GOMP_loop_ordered_guided_next
	.align 4
	.global GOMP_loop_ordered_runtime_next
	.type	GOMP_loop_ordered_runtime_next, #function
	.proc	00
GOMP_loop_ordered_runtime_next:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+68], %o0
	ld	[%fp+72], %o1
	call	omp_next_chunk, 0
	 nop
	mov	%o0, %g1
	xor	%g1, 0, %g1
	subcc	%g0, %g1, %g0
	addx	%g0, 0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_loop_ordered_runtime_next, .-GOMP_loop_ordered_runtime_next
	.align 4
	.global GOMP_loop_end
	.type	GOMP_loop_end, #function
	.proc	020
GOMP_loop_end:
	save	%sp, -104, %sp
	call	omp_this_thread, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %o0
	call	omp_leave_work_share, 0
	 nop
	ld	[%fp-4], %o0
	call	omp_barrier, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_loop_end, .-GOMP_loop_end
	.align 4
	.global GOMP_loop_end_nowait
	.type	GOMP_loop_end_nowait, #function
	.proc	020
GOMP_loop_end_nowait:
	save	%sp, -96, %sp
	call	omp_this_thread, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %o0
	call	omp_leave_work_share, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_loop_end_nowait, .-GOMP_loop_end_nowait
	.align 4
	.global GOMP_parallel_loop_static_start
	.type	GOMP_parallel_loop_static_start, #function
	.proc	020
GOMP_parallel_loop_static_start:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	st	%i3, [%fp+80]
	st	%i4, [%fp+84]
	st	%i5, [%fp+88]
	ld	[%fp+84], %g1
	st	%g1, [%sp+92]
	ld	[%fp+88], %g1
	st	%g1, [%sp+96]
	ld	[%fp+92], %g1
	st	%g1, [%sp+100]
	ld	[%fp+68], %o0
	ld	[%fp+72], %o1
	ld	[%fp+76], %o2
	mov	1, %o3
	mov	1, %o4
	ld	[%fp+80], %o5
	call	omp_start_region, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_parallel_loop_static_start, .-GOMP_parallel_loop_static_start
	.align 4
	.global GOMP_parallel_loop_dynamic_start
	.type	GOMP_parallel_loop_dynamic_start, #function
	.proc	020
GOMP_parallel_loop_dynamic_start:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	st	%i3, [%fp+80]
	st	%i4, [%fp+84]
	st	%i5, [%fp+88]
	ld	[%fp+84], %g1
	st	%g1, [%sp+92]
	ld	[%fp+88], %g1
	st	%g1, [%sp+96]
	ld	[%fp+92], %g1
	st	%g1, [%sp+100]
	ld	[%fp+68], %o0
	ld	[%fp+72], %o1
	ld	[%fp+76], %o2
	mov	1, %o3
	mov	2, %o4
	ld	[%fp+80], %o5
	call	omp_start_region, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_parallel_loop_dynamic_start, .-GOMP_parallel_loop_dynamic_start
	.align 4
	.global GOMP_parallel_loop_guided_start
	.type	GOMP_parallel_loop_guided_start, #function
	.proc	020
GOMP_parallel_loop_guided_start:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	st	%i3, [%fp+80]
	st	%i4, [%fp+84]
	st	%i5, [%fp+88]
	ld	[%fp+84], %g1
	st	%g1, [%sp+92]
	ld	[%fp+88], %g1
	st	%g1, [%sp+96]
	ld	[%fp+92], %g1
	st	%g1, [%sp+100]
	ld	[%fp+68], %o0
	ld	[%fp+72], %o1
	ld	[%fp+76], %o2
	mov	1, %o3
	mov	3, %o4
	ld	[%fp+80], %o5
	call	omp_start_region, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_parallel_loop_guided_start, .-GOMP_parallel_loop_guided_start
	.align 4
	.global GOMP_parallel_loop_runtime_start
	.type	GOMP_parallel_loop_runtime_start, #function
	.proc	020
GOMP_parallel_loop_runtime_start:
	save	%sp, -120, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	st	%i3, [%fp+80]
	st	%i4, [%fp+84]
	st	%i5, [%fp+88]
	call	omp_this_thread, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	ld	[%g1+24], %g1
	ld	[%fp-4], %g2
	ld	[%g2+28], %g2
	ld	[%fp+84], %g3
	st	%g3, [%sp+92]
	ld	[%fp+88], %g3
	st	%g3, [%sp+96]
	st	%g2, [%sp+100]
	ld	[%fp+68], %o0
	ld	[%fp+72], %o1
	ld	[%fp+76], %o2
	mov	1, %o3
	mov	%g1, %o4
	ld	[%fp+80], %o5
	call	omp_start_region, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_parallel_loop_runtime_start, .-GOMP_parallel_loop_runtime_start
	.align 4
	.type	omp_next_section, #function
	.proc	016
omp_next_section:
	save	%sp, -104, %sp
	add	%fp, -4, %g2
	add	%fp, -8, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	omp_next_chunk, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	be	.LL238
	 nop
	ld	[%fp-4], %g1
	b	.LL239
	 nop
.LL238:
	mov	0, %g1
.LL239:
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_next_section, .-omp_next_section
	.align 4
	.global GOMP_sections_start
	.type	GOMP_sections_start, #function
	.proc	016
GOMP_sections_start:
	save	%sp, -120, %sp
	st	%i0, [%fp+68]
	call	omp_this_thread, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-8]
	add	%fp, -12, %g1
	ld	[%fp-8], %o0
	mov	%g1, %o1
	call	omp_enter_work_share, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-12], %g1
	cmp	%g1, 0
	be	.LL242
	 nop
	ld	[%fp+68], %g1
	add	%g1, 1, %g1
	st	%g0, [%sp+92]
	ld	[%fp-4], %o0
	mov	2, %o1
	mov	1, %o2
	mov	%g1, %o3
	mov	1, %o4
	mov	1, %o5
	call	omp_fill_in_loop, 0
	 nop
.LL242:
	ld	[%fp-4], %g1
	mov	%g1, %o0
	call	release_mutex_using_swap, 0
	 nop
	call	omp_next_section, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_sections_start, .-GOMP_sections_start
	.align 4
	.global GOMP_sections_next
	.type	GOMP_sections_next, #function
	.proc	016
GOMP_sections_next:
	save	%sp, -96, %sp
	call	omp_next_section, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_sections_next, .-GOMP_sections_next
	.align 4
	.global GOMP_sections_end
	.type	GOMP_sections_end, #function
	.proc	020
GOMP_sections_end:
	save	%sp, -96, %sp
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_sections_end, .-GOMP_sections_end
	.align 4
	.global GOMP_sections_end_nowait
	.type	GOMP_sections_end_nowait, #function
	.proc	020
GOMP_sections_end_nowait:
	save	%sp, -96, %sp
	call	GOMP_loop_end_nowait, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_sections_end_nowait, .-GOMP_sections_end_nowait
	.align 4
	.global GOMP_parallel_sections_start
	.type	GOMP_parallel_sections_start, #function
	.proc	020
GOMP_parallel_sections_start:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	st	%i3, [%fp+80]
	ld	[%fp+80], %g1
	add	%g1, 1, %g1
	st	%g1, [%sp+92]
	mov	1, %g1
	st	%g1, [%sp+96]
	mov	1, %g1
	st	%g1, [%sp+100]
	ld	[%fp+68], %o0
	ld	[%fp+72], %o1
	ld	[%fp+76], %o2
	mov	1, %o3
	mov	2, %o4
	mov	1, %o5
	call	omp_start_region, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_parallel_sections_start, .-GOMP_parallel_sections_start
	.align 4
	.global GOMP_single_start
	.type	GOMP_single_start, #function
	.proc	00
GOMP_single_start:
	save	%sp, -112, %sp
	call	omp_this_thread, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-8]
	add	%fp, -12, %g1
	ld	[%fp-8], %o0
	mov	%g1, %o1
	call	omp_enter_work_share, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	mov	%g1, %o0
	call	release_mutex_using_swap, 0
	 nop
	ld	[%fp-8], %o0
	call	omp_leave_work_share, 0
	 nop
	ld	[%fp-12], %g1
	xor	%g1, 0, %g1
	subcc	%g0, %g1, %g0
	addx	%g0, 0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_single_start, .-GOMP_single_start
	.align 4
	.global GOMP_single_copy_start
	.type	GOMP_single_copy_start, #function
	.proc	0120
GOMP_single_copy_start:
	save	%sp, -112, %sp
	call	omp_this_thread, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-12]
	add	%fp, -16, %g1
	ld	[%fp-12], %o0
	mov	%g1, %o1
	call	omp_enter_work_share, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	mov	%g1, %o0
	call	release_mutex_using_swap, 0
	 nop
	ld	[%fp-16], %g1
	cmp	%g1, 0
	be	.LL255
	 nop
	mov	0, %g1
	b	.LL256
	 nop
.LL255:
	ld	[%fp-12], %o0
	call	omp_barrier, 0
	 nop
	ld	[%fp-4], %g1
	add	%g1, 44, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %o0
	call	omp_leave_work_share, 0
	 nop
	ld	[%fp-8], %g1
.LL256:
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_single_copy_start, .-GOMP_single_copy_start
	.align 4
	.global GOMP_single_copy_end
	.type	GOMP_single_copy_end, #function
	.proc	020
GOMP_single_copy_end:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	call	omp_this_thread, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %o0
	call	omp_current_work_share, 0
	 nop
	mov	%o0, %g1
	ld	[%fp+68], %g2
	st	%g2, [%g1+44]
	ld	[%fp-4], %o0
	call	omp_barrier, 0
	 nop
	ld	[%fp-4], %o0
	call	omp_leave_work_share, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_single_copy_end, .-GOMP_single_copy_end
	.align 4
	.global GOMP_task
	.type	GOMP_task, #function
	.proc	020
GOMP_task:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	st	%i3, [%fp+80]
	st	%i4, [%fp+84]
	mov	%i5, %g1
	stb	%g1, [%fp+88]
	ld	[%fp+76], %g1
	cmp	%g1, 0
	be	.LL261
	 nop
	ld	[%fp+80], %g2
	ld	[%fp+84], %g1
	add	%g2, %g1, %g1
	add	%g1, -1, %g1
	add	%g1, 7, %g1
	srl	%g1, 3, %g1
	sll	%g1, 3, %g1
	add	%g1, 7, %g1
	srl	%g1, 3, %g1
	sll	%g1, 3, %g1
	sub	%sp, %g1, %sp
	add	%sp, 92, %g1
	add	%g1, 7, %g1
	srl	%g1, 3, %g1
	sll	%g1, 3, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g2
	ld	[%fp+84], %g1
	add	%g2, %g1, %g1
	add	%g1, -1, %g2
	ld	[%fp+84], %g1
	sub	%g0, %g1, %g1
	and	%g2, %g1, %g1
	st	%g1, [%fp-4]
	ld	[%fp+76], %g1
	ld	[%fp-4], %o0
	ld	[%fp+72], %o1
	call	%g1, 0
	 nop
	ld	[%fp+68], %g1
	ld	[%fp-4], %o0
	call	%g1, 0
	 nop
	b	.LL263
	 nop
.LL261:
	ld	[%fp+68], %g1
	ld	[%fp+72], %o0
	call	%g1, 0
	 nop
.LL263:
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_task, .-GOMP_task
	.align 4
	.global GOMP_taskwait
	.type	GOMP_taskwait, #function
	.proc	020
GOMP_taskwait:
	save	%sp, -96, %sp
	restore
	jmp	%o7+8
	 nop
	.size	GOMP_taskwait, .-GOMP_taskwait
	.align 4
	.global omp_set_num_threads
	.type	omp_set_num_threads, #function
	.proc	020
omp_set_num_threads:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	cmp	%g1, 0
	ble	.LL268
	 nop
	call	omp_this_thread, 0
	 nop
	mov	%o0, %g1
	ld	[%fp+68], %g2
	st	%g2, [%g1+20]
.LL268:
	restore
	jmp	%o7+8
	 nop
	.size	omp_set_num_threads, .-omp_set_num_threads
	.align 4
	.global omp_get_num_threads
	.type	omp_get_num_threads, #function
	.proc	04
omp_get_num_threads:
	save	%sp, -96, %sp
	call	omp_this_thread, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %o0
	call	omp_current_team_size, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_get_num_threads, .-omp_get_num_threads
	.align 4
	.global omp_get_max_threads
	.type	omp_get_max_threads, #function
	.proc	04
omp_get_max_threads:
	save	%sp, -104, %sp
	call	omp_this_thread, 0
	 nop
	mov	%o0, %g1
	ld	[%g1+20], %g1
	st	%g1, [%fp-4]
	sethi	%hi(omp_num_procs), %g1
	or	%g1, %lo(omp_num_procs), %g1
	ld	[%g1], %g1
	ld	[%fp-4], %g2
	cmp	%g1, %g2
	ble	.LL272
	 nop
	mov	%g2, %g1
.LL272:
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_get_max_threads, .-omp_get_max_threads
	.align 4
	.global omp_get_thread_num
	.type	omp_get_thread_num, #function
	.proc	04
omp_get_thread_num:
	save	%sp, -96, %sp
	call	omp_this_thread, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %o0
	call	omp_current_thread_num, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_get_thread_num, .-omp_get_thread_num
	.align 4
	.global omp_get_num_procs
	.type	omp_get_num_procs, #function
	.proc	04
omp_get_num_procs:
	save	%sp, -96, %sp
	sethi	%hi(omp_num_procs), %g1
	or	%g1, %lo(omp_num_procs), %g1
	ld	[%g1], %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_get_num_procs, .-omp_get_num_procs
	.align 4
	.global omp_in_parallel
	.type	omp_in_parallel, #function
	.proc	04
omp_in_parallel:
	save	%sp, -96, %sp
	call	omp_this_thread, 0
	 nop
	mov	%o0, %g1
	ld	[%g1], %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_in_parallel, .-omp_in_parallel
	.align 4
	.global omp_set_dynamic
	.type	omp_set_dynamic, #function
	.proc	020
omp_set_dynamic:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	restore
	jmp	%o7+8
	 nop
	.size	omp_set_dynamic, .-omp_set_dynamic
	.align 4
	.global omp_get_dynamic
	.type	omp_get_dynamic, #function
	.proc	04
omp_get_dynamic:
	save	%sp, -96, %sp
	mov	0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_get_dynamic, .-omp_get_dynamic
	.align 4
	.global omp_set_nested
	.type	omp_set_nested, #function
	.proc	020
omp_set_nested:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	restore
	jmp	%o7+8
	 nop
	.size	omp_set_nested, .-omp_set_nested
	.align 4
	.global omp_get_nested
	.type	omp_get_nested, #function
	.proc	04
omp_get_nested:
	save	%sp, -96, %sp
	mov	0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_get_nested, .-omp_get_nested
	.align 4
	.global omp_set_schedule
	.type	omp_set_schedule, #function
	.proc	020
omp_set_schedule:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	call	omp_this_thread, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp+68], %g2
	ld	[%fp-4], %g1
	st	%g2, [%g1+24]
	ld	[%fp-4], %g1
	ld	[%fp+72], %g2
	st	%g2, [%g1+28]
	restore
	jmp	%o7+8
	 nop
	.size	omp_set_schedule, .-omp_set_schedule
	.align 4
	.global omp_get_schedule
	.type	omp_get_schedule, #function
	.proc	020
omp_get_schedule:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	call	omp_this_thread, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	ld	[%g1+24], %g1
	mov	%g1, %g2
	ld	[%fp+68], %g1
	st	%g2, [%g1]
	ld	[%fp-4], %g1
	ld	[%g1+28], %g2
	ld	[%fp+72], %g1
	st	%g2, [%g1]
	restore
	jmp	%o7+8
	 nop
	.size	omp_get_schedule, .-omp_get_schedule
	.align 4
	.global omp_get_thread_limit
	.type	omp_get_thread_limit, #function
	.proc	04
omp_get_thread_limit:
	save	%sp, -96, %sp
	sethi	%hi(omp_num_procs), %g1
	or	%g1, %lo(omp_num_procs), %g1
	ld	[%g1], %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_get_thread_limit, .-omp_get_thread_limit
	.align 4
	.global omp_set_max_active_levels
	.type	omp_set_max_active_levels, #function
	.proc	020
omp_set_max_active_levels:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	restore
	jmp	%o7+8
	 nop
	.size	omp_set_max_active_levels, .-omp_set_max_active_levels
	.align 4
	.global omp_get_max_active_levels
	.type	omp_get_max_active_levels, #function
	.proc	04
omp_get_max_active_levels:
	save	%sp, -96, %sp
	mov	1, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_get_max_active_levels, .-omp_get_max_active_levels
	.align 4
	.global omp_get_level
	.type	omp_get_level, #function
	.proc	04
omp_get_level:
	save	%sp, -96, %sp
	call	omp_this_thread, 0
	 nop
	mov	%o0, %g1
	ld	[%g1+16], %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_get_level, .-omp_get_level
	.align 4
	.global omp_get_active_level
	.type	omp_get_active_level, #function
	.proc	04
omp_get_active_level:
	save	%sp, -96, %sp
	call	omp_this_thread, 0
	 nop
	mov	%o0, %g1
	ld	[%g1], %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_get_active_level, .-omp_get_active_level
	.align 4
	.global omp_get_ancestor_thread_num
	.type	omp_get_ancestor_thread_num, #function
	.proc	04
omp_get_ancestor_thread_num:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	call	omp_this_thread, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp+68], %g1
	cmp	%g1, 0
	bl	.LL303
	 nop
	ld	[%fp-4], %g1
	ld	[%g1+16], %g1
	mov	%g1, %g2
	ld	[%fp+68], %g1
	cmp	%g2, %g1
	bge	.LL304
	 nop
.LL303:
	mov	-1, %g1
	b	.LL305
	 nop
.LL304:
	ld	[%fp+68], %g1
	cmp	%g1, 1
	bne	.LL306
	 nop
	ld	[%fp-4], %g1
	ld	[%g1], %g1
	cmp	%g1, 0
	be	.LL306
	 nop
	ld	[%fp-4], %g1
	ld	[%g1+4], %g1
	b	.LL307
	 nop
.LL306:
	mov	0, %g1
.LL307:
.LL305:
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_get_ancestor_thread_num, .-omp_get_ancestor_thread_num
	.align 4
	.global omp_get_team_size
	.type	omp_get_team_size, #function
	.proc	04
omp_get_team_size:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	call	omp_this_thread, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp+68], %g1
	cmp	%g1, 0
	bl	.LL310
	 nop
	ld	[%fp-4], %g1
	ld	[%g1+16], %g1
	mov	%g1, %g2
	ld	[%fp+68], %g1
	cmp	%g2, %g1
	bge	.LL311
	 nop
.LL310:
	mov	-1, %g1
	b	.LL312
	 nop
.LL311:
	ld	[%fp+68], %g1
	cmp	%g1, 1
	bne	.LL313
	 nop
	ld	[%fp-4], %g1
	ld	[%g1], %g1
	cmp	%g1, 0
	be	.LL313
	 nop
	ld	[%fp-4], %g1
	ld	[%g1+8], %g1
	b	.LL314
	 nop
.LL313:
	mov	1, %g1
.LL314:
.LL312:
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_get_team_size, .-omp_get_team_size
	.align 4
	.global omp_init_lock
	.type	omp_init_lock, #function
	.proc	020
omp_init_lock:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	st	%g0, [%g1]
	restore
	jmp	%o7+8
	 nop
	.size	omp_init_lock, .-omp_init_lock
	.align 4
	.global omp_destroy_lock
	.type	omp_destroy_lock, #function
	.proc	020
omp_destroy_lock:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	restore
	jmp	%o7+8
	 nop
	.size	omp_destroy_lock, .-omp_destroy_lock
	.align 4
	.global omp_set_lock
	.type	omp_set_lock, #function
	.proc	020
omp_set_lock:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	mov	%g1, %o0
	call	acquire_mutex_using_swap, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	omp_set_lock, .-omp_set_lock
	.align 4
	.global omp_unset_lock
	.type	omp_unset_lock, #function
	.proc	020
omp_unset_lock:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	mov	%g1, %o0
	call	release_mutex_using_swap, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	omp_unset_lock, .-omp_unset_lock
	.align 4
	.global omp_test_lock
	.type	omp_test_lock, #function
	.proc	04
omp_test_lock:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	mov	%g1, %o0
	mov	1, %o1
	call	atomic_swap, 0
	 nop
	mov	%o0, %g1
	xor	%g1, 0, %g1
	subcc	%g0, %g1, %g0
	subx	%g0, -1, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_test_lock, .-omp_test_lock
	.align 4
	.global omp_init_nest_lock
	.type	omp_init_nest_lock, #function
	.proc	020
omp_init_nest_lock:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	st	%g0, [%g1]
	ld	[%fp+68], %g1
	st	%g0, [%g1+4]
	ld	[%fp+68], %g1
	st	%g0, [%g1+8]
	restore
	jmp	%o7+8
	 nop
	.size	omp_init_nest_lock, .-omp_init_nest_lock
	.align 4
	.global omp_destroy_nest_lock
	.type	omp_destroy_nest_lock, #function
	.proc	020
omp_destroy_nest_lock:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	restore
	jmp	%o7+8
	 nop
	.size	omp_destroy_nest_lock, .-omp_destroy_nest_lock
	.align 4
	.type	omp_nest_owner_id, #function
	.proc	016
omp_nest_owner_id:
	save	%sp, -96, %sp
	call	this_core_id, 0
	 nop
	mov	%o0, %g1
	add	%g1, 1, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_nest_owner_id, .-omp_nest_owner_id
	.align 4
	.global omp_set_nest_lock
	.type	omp_set_nest_lock, #function
	.proc	020
omp_set_nest_lock:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	call	omp_nest_owner_id, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp+68], %g1
	add	%g1, 4, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g2
	ld	[%fp-4], %g1
	cmp	%g2, %g1
	be	.LL333
	 nop
	ld	[%fp+68], %g1
	mov	%g1, %o0
	call	acquire_mutex_using_swap, 0
	 nop
	ld	[%fp+68], %g1
	ld	[%fp-4], %g2
	st	%g2, [%g1+4]
.LL333:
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
	.size	omp_set_nest_lock, .-omp_set_nest_lock
	.align 4
	.global omp_unset_nest_lock
	.type	omp_unset_nest_lock, #function
	.proc	020
omp_unset_nest_lock:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	add	%g1, 8, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	add	%g1, -1, %g1
	st	%g1, [%fp-4]
	ld	[%fp+68], %g1
	ld	[%fp-4], %g2
	st	%g2, [%g1+8]
	ld	[%fp-4], %g1
	cmp	%g1, 0
	bne	.LL337
	 nop
	ld	[%fp+68], %g1
	st	%g0, [%g1+4]
	ld	[%fp+68], %g1
	mov	%g1, %o0
	call	release_mutex_using_swap, 0
	 nop
.LL337:
	restore
	jmp	%o7+8
	 nop
	.size	omp_unset_nest_lock, .-omp_unset_nest_lock
	.align 4
	.global omp_test_nest_lock
	.type	omp_test_nest_lock, #function
	.proc	04
omp_test_nest_lock:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	call	omp_nest_owner_id, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-8]
	ld	[%fp+68], %g1
	add	%g1, 4, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g2
	ld	[%fp-8], %g1
	cmp	%g2, %g1
	be	.LL339
	 nop
	ld	[%fp+68], %g1
	mov	%g1, %o0
	mov	1, %o1
	call	atomic_swap, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	be	.LL340
	 nop
	mov	0, %g1
	b	.LL341
	 nop
.LL340:
	ld	[%fp+68], %g1
	ld	[%fp-8], %g2
	st	%g2, [%g1+4]
.LL339:
	ld	[%fp+68], %g1
	add	%g1, 8, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-4]
	ld	[%fp+68], %g1
	ld	[%fp-4], %g2
	st	%g2, [%g1+8]
	ld	[%fp-4], %g1
.LL341:
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_test_nest_lock, .-omp_test_nest_lock
	.align 4
	.global omp_end_program
	.type	omp_end_program, #function
	.proc	020
omp_end_program:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	call	omp_stop_workers, 0
	 nop
	ld	[%fp+68], %o0
	ld	[%fp+72], %o1
	call	omp_halt_this_core, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	omp_end_program, .-omp_end_program
	.align 4
	.type	omp_take_census, #function
	.proc	020
omp_take_census:
	save	%sp, -104, %sp
	sethi	%hi(omp_num_procs), %g1
	or	%g1, %lo(omp_num_procs), %g1
	mov	1, %g2
	st	%g2, [%g1]
	mov	1, %g1
	st	%g1, [%fp-8]
	b	.LL346
	 nop
.LL351:
	st	%g0, [%fp-4]
	b	.LL347
	 nop
.LL350:
	ld	[%fp-4], %g2
	sethi	%hi(19456), %g1
	or	%g1, 543, %g1
	cmp	%g2, %g1
	bgu	.LL353
	 nop
.LL348:
	ld	[%fp-4], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-4]
.LL347:
	ld	[%fp-8], %g1
	sll	%g1, 2, %g2
	sethi	%hi(omp_core_online), %g1
	or	%g1, %lo(omp_core_online), %g1
	add	%g2, %g1, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 1
	bne	.LL350
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g2
	sethi	%hi(omp_num_procs), %g1
	or	%g1, %lo(omp_num_procs), %g1
	st	%g2, [%g1]
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
.LL346:
	ld	[%fp-8], %g1
	cmp	%g1, 3
	bleu	.LL351
	 nop
	b	.LL352
	 nop
.LL353:
	nop
.LL352:
	restore
	jmp	%o7+8
	 nop
	.size	omp_take_census, .-omp_take_census
	.align 4
	.type	omp_enable_fpu, #function
	.proc	020
omp_enable_fpu:
	save	%sp, -104, %sp
! 1067 "/media/nehak/work/1_Research/SparcV8_model.git/compiler/sparc_common_routines/omp.h" 1
	rd %psr, %g1
! 0 "" 2
	st	%g1, [%fp-4]
	ld	[%fp-4], %g2
	sethi	%hi(4096), %g1
	or	%g2, %g1, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
! 1069 "/media/nehak/work/1_Research/SparcV8_model.git/compiler/sparc_common_routines/omp.h" 1
	wr %g1, %psr
	nop
	nop
	nop
! 0 "" 2
	restore
	jmp	%o7+8
	 nop
	.size	omp_enable_fpu, .-omp_enable_fpu
	.align 4
	.type	omp_thread_local_bytes, #function
	.proc	016
omp_thread_local_bytes:
	save	%sp, -104, %sp
	sethi	%hi(__tls_align), %g1
	or	%g1, %lo(__tls_align), %g1
	st	%g1, [%fp-4]
	sethi	%hi(__tdata_start), %g1
	or	%g1, %lo(__tdata_start), %g1
	ld	[%fp-4], %g2
	sub	%g2, %g1, %g2
	sethi	%hi(__tbss_end), %g1
	or	%g1, %lo(__tbss_end), %g1
	add	%g1, -1, %g1
	add	%g2, %g1, %g2
	ld	[%fp-4], %g1
	sub	%g0, %g1, %g1
	and	%g2, %g1, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_thread_local_bytes, .-omp_thread_local_bytes
	.align 4
	.type	omp_set_up_thread_local_variables, #function
	.proc	020
omp_set_up_thread_local_variables:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	call	omp_thread_local_bytes, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-12]
	sethi	%hi(__tdata_end), %g1
	or	%g1, %lo(__tdata_end), %g2
	sethi	%hi(__tdata_start), %g1
	or	%g1, %lo(__tdata_start), %g1
	sub	%g2, %g1, %g1
	st	%g1, [%fp-8]
	ld	[%fp+68], %g2
	ld	[%fp-12], %g1
	add	%g2, %g1, %g1
	st	%g1, [%fp-4]
	st	%g0, [%fp-16]
	b	.LL359
	 nop
.LL362:
	ld	[%fp+68], %g2
	ld	[%fp-16], %g1
	add	%g2, %g1, %g2
	ld	[%fp-16], %g3
	ld	[%fp-8], %g1
	cmp	%g3, %g1
	bgeu	.LL360
	 nop
	ld	[%fp-16], %g1
	sethi	%hi(__tdata_start), %g3
	or	%g3, %lo(__tdata_start), %g3
	ldub	[%g3+%g1], %g1
	b	.LL361
	 nop
.LL360:
	mov	0, %g1
.LL361:
	stb	%g1, [%g2]
	ld	[%fp-16], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-16]
.LL359:
	ld	[%fp-16], %g2
	ld	[%fp-12], %g1
	cmp	%g2, %g1
	blu	.LL362
	 nop
	ld	[%fp-4], %g1
! 1091 "/media/nehak/work/1_Research/SparcV8_model.git/compiler/sparc_common_routines/omp.h" 1
	mov %g1, %g7
! 0 "" 2
	restore
	jmp	%o7+8
	 nop
	.size	omp_set_up_thread_local_variables, .-omp_set_up_thread_local_variables
	.align 4
	.global main
	.type	main, #function
	.proc	04
main:
	save	%sp, -112, %sp
	call	this_core_id, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-12]
	ld	[%fp-12], %g1
	smul	%g1, 644, %g2
	sethi	%hi(omp_threads), %g1
	or	%g1, %lo(omp_threads), %g1
	add	%g2, %g1, %g1
	st	%g1, [%fp-8]
	call	omp_thread_local_bytes, 0
	 nop
	mov	%o0, %g1
	add	%g1, 8, %g1
	add	%g1, 7, %g1
	srl	%g1, 3, %g1
	sll	%g1, 3, %g1
	add	%g1, 7, %g1
	srl	%g1, 3, %g1
	sll	%g1, 3, %g1
	sub	%sp, %g1, %sp
	add	%sp, 92, %g1
	add	%g1, 7, %g1
	srl	%g1, 3, %g1
	sll	%g1, 3, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	add	%g1, 7, %g1
	and	%g1, -8, %g1
	mov	%g1, %o0
	call	omp_set_up_thread_local_variables, 0
	 nop
	call	omp_enable_fpu, 0
	 nop
	ld	[%fp-8], %g1
	mov	1, %g2
	st	%g2, [%g1+8]
	ld	[%fp-8], %g1
	mov	-1, %g2
	st	%g2, [%g1+32]
	ld	[%fp-12], %g1
	cmp	%g1, 0
	be	.LL365
	 nop
	ld	[%fp-12], %g1
	sethi	%hi(omp_core_online), %g2
	or	%g2, %lo(omp_core_online), %g2
	sll	%g1, 2, %g1
	mov	1, %g3
	st	%g3, [%g2+%g1]
	ld	[%fp-12], %o0
	call	omp_worker_loop, 0
	 nop
.LL365:
	call	omp_take_census, 0
	 nop
	sethi	%hi(omp_num_procs), %g1
	or	%g1, %lo(omp_num_procs), %g1
	ld	[%g1], %g1
	mov	%g1, %g2
	ld	[%fp-8], %g1
	st	%g2, [%g1+20]
	ld	[%fp-8], %g1
	mov	2, %g2
	st	%g2, [%g1+24]
	ld	[%fp-8], %g1
	mov	1, %g2
	st	%g2, [%g1+28]
	call	omp_program_main, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %o0
	mov	0, %o1
	call	omp_end_program, 0
	 nop
	mov	0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	main, .-main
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
	be	.LL372
	 nop
	mov	1, %g1
	b	.LL373
	 nop
.LL372:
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
.LL373:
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
	be	.LL378
	 nop
	mov	1, %g1
	b	.LL379
	 nop
.LL378:
	ld	[%fp-4], %g2
	ld	[%fp-8], %g1
	or	%g2, %g1, %g1
	mov	%g1, %o0
	ld	[%fp+68], %o1
	call	__ajit_store_word_mmu_bypass__, 0
	 nop
	mov	0, %g1
.LL379:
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
	be	.LL390
	 nop
	sethi	%hi(ipi_program_handler), %g1
	or	%g1, %lo(ipi_program_handler), %g1
	ld	[%fp+68], %g2
	st	%g2, [%g1]
.LL390:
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
	be	.LL399
	 nop
	ld	[%fp-12], %g1
	srl	%g1, 24, %g2
	ld	[%fp+68], %g1
	st	%g2, [%g1]
.LL399:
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
	.type	tlb_shootdown_start_on_this_core, #function
	.proc	020
tlb_shootdown_start_on_this_core:
	save	%sp, -96, %sp
	mov	0, %o0
	call	ipi_start_on_this_core, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	tlb_shootdown_start_on_this_core, .-tlb_shootdown_start_on_this_core
	.align 4
	.type	tlb_shootdown_send_ipi, #function
	.proc	04
tlb_shootdown_send_ipi:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%g0, [%fp-4]
	b	.LL412
	 nop
.LL415:
	ld	[%fp+68], %o0
	call	ipi_pending, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL413
	 nop
	ld	[%fp+68], %o0
	mov	-16, %o1
	call	ipi_try_send, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL413
	 nop
	mov	1, %g1
	b	.LL414
	 nop
.LL413:
	ld	[%fp-4], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-4]
.LL412:
	ld	[%fp-4], %g2
	sethi	%hi(1999872), %g1
	or	%g1, 127, %g1
	cmp	%g2, %g1
	bleu	.LL415
	 nop
	mov	0, %g1
.LL414:
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	tlb_shootdown_send_ipi, .-tlb_shootdown_send_ipi
	.align 4
	.type	tlb_shootdown_page, #function
	.proc	016
tlb_shootdown_page:
	save	%sp, -120, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	st	%g0, [%fp-12]
	call	this_core_id, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-8]
	st	%g0, [%fp-4]
	ld	[%fp+68], %o0
	ld	[%fp+72], %o1
	call	tlb_flush_page, 0
	 nop
	sethi	%hi(shootdown_lock), %g1
	or	%g1, %lo(shootdown_lock), %g1
	mov	%g1, %o0
	call	acquire_mutex_using_ldstub, 0
	 nop
	sethi	%hi(shootdown_number), %g1
	or	%g1, %lo(shootdown_number), %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-16]
	sethi	%hi(shootdown_va), %g1
	or	%g1, %lo(shootdown_va), %g1
	ld	[%fp+68], %o0
	mov	%g1, %o1
	call	__ajit_store_word_mmu_bypass__, 0
	 nop
	sethi	%hi(shootdown_context), %g1
	or	%g1, %lo(shootdown_context), %g1
	ld	[%fp+72], %o0
	mov	%g1, %o1
	call	__ajit_store_word_mmu_bypass__, 0
	 nop
	sethi	%hi(shootdown_number), %g1
	or	%g1, %lo(shootdown_number), %g1
	ld	[%fp-16], %o0
	mov	%g1, %o1
	call	__ajit_store_word_mmu_bypass__, 0
	 nop
	st	%g0, [%fp-24]
	b	.LL418
	 nop
.LL420:
	ld	[%fp-24], %g2
	ld	[%fp-8], %g1
	cmp	%g2, %g1
	be	.LL419
	 nop
	ld	[%fp-24], %o0
	call	tlb_shootdown_send_ipi, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL419
	 nop
	ld	[%fp-24], %g1
	mov	1, %g2
	sll	%g2, %g1, %g1
	ld	[%fp-4], %g2
	or	%g2, %g1, %g1
	st	%g1, [%fp-4]
.LL419:
	ld	[%fp-24], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-24]
.LL418:
	ld	[%fp-24], %g2
	ld	[%fp+76], %g1
	cmp	%g2, %g1
	blu	.LL420
	 nop
	st	%g0, [%fp-24]
	b	.LL421
	 nop
.LL428:
	ld	[%fp-24], %g2
	ld	[%fp-8], %g1
	cmp	%g2, %g1
	be	.LL430
	 nop
.LL422:
	ld	[%fp-24], %g1
	mov	1, %g2
	sll	%g2, %g1, %g2
	ld	[%fp-4], %g1
	and	%g2, %g1, %g1
	cmp	%g1, 0
	be	.LL424
	 nop
	ld	[%fp-12], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-12]
	b	.LL423
	 nop
.LL424:
	st	%g0, [%fp-20]
	b	.LL425
	 nop
.LL427:
	ld	[%fp-20], %g2
	sethi	%hi(1999872), %g1
	or	%g1, 127, %g1
	cmp	%g2, %g1
	bleu	.LL426
	 nop
	ld	[%fp-12], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-12]
	b	.LL423
	 nop
.LL426:
	ld	[%fp-20], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-20]
.LL425:
	ld	[%fp-24], %g1
	sll	%g1, 2, %g2
	sethi	%hi(shootdown_done), %g1
	or	%g1, %lo(shootdown_done), %g1
	add	%g2, %g1, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g2
	ld	[%fp-16], %g1
	cmp	%g2, %g1
	bne	.LL427
	 nop
	b	.LL423
	 nop
.LL430:
	nop
.LL423:
	ld	[%fp-24], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-24]
.LL421:
	ld	[%fp-24], %g2
	ld	[%fp+76], %g1
	cmp	%g2, %g1
	blu	.LL428
	 nop
	sethi	%hi(shootdown_lock), %g1
	or	%g1, %lo(shootdown_lock), %g1
	mov	%g1, %o0
	call	release_mutex_using_ldstub, 0
	 nop
	ld	[%fp-12], %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	tlb_shootdown_page, .-tlb_shootdown_page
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
	bne	.LL432
	 nop
	mov	0, %o0
	call	ipi_receive, 0
	 nop
	call	tlb_shootdown_answer, 0
	 nop
	b	.LL437
	 nop
.LL432:
	ld	[%fp-4], %g1
	cmp	%g1, -15
	bne	.LL434
	 nop
	mov	0, %o0
	call	ipi_receive, 0
	 nop
	sethi	%hi(ipi_tick_handler), %g1
	or	%g1, %lo(ipi_tick_handler), %g1
	ld	[%g1], %g1
	cmp	%g1, 0
	be	.LL438
	 nop
	sethi	%hi(ipi_tick_handler), %g1
	or	%g1, %lo(ipi_tick_handler), %g1
	ld	[%g1], %g1
	call	%g1, 0
	 nop
	b	.LL437
	 nop
.LL434:
	sethi	%hi(ipi_program_handler), %g1
	or	%g1, %lo(ipi_program_handler), %g1
	ld	[%g1], %g1
	cmp	%g1, 0
	be	.LL436
	 nop
	sethi	%hi(ipi_program_handler), %g1
	or	%g1, %lo(ipi_program_handler), %g1
	ld	[%g1], %g1
	call	%g1, 0
	 nop
	b	.LL437
	 nop
.LL436:
	mov	0, %o0
	call	ipi_receive, 0
	 nop
	b	.LL437
	 nop
.LL438:
	nop
.LL437:
	restore
	jmp	%o7+8
	 nop
	.size	platform_ipi_handler, .-platform_ipi_handler
	.align 4
	.type	report, #function
	.proc	020
report:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+72], %g1
	cmp	%g1, 31
	bgu	.LL440
	 nop
	ld	[%fp+72], %g1
	mov	1, %g2
	sll	%g2, %g1, %g1
	add	%g1, -1, %g1
	b	.LL441
	 nop
.LL440:
	mov	-1, %g1
.LL441:
	st	%g1, [%fp-8]
	ld	[%fp+68], %g2
	ld	[%fp-8], %g1
	xor	%g2, %g1, %g1
	subcc	%g0, %g1, %g0
	subx	%g0, -1, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %o0
	ld	[%fp+68], %o1
	call	omp_end_program, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	report, .-report
	.local	context_table
	.common	context_table,1024,1024
	.local	l1_tables
	.common	l1_tables,4096,1024
	.local	l2_tables
	.common	l2_tables,1024,1024
	.local	l3_tables
	.common	l3_tables,1024,1024
	.align 4
	.type	build_context, #function
	.proc	020
build_context:
	save	%sp, -160, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	ld	[%fp+68], %g2
	sll	%g2, 8, %g3
	sethi	%hi(l3_tables), %g2
	or	%g2, %lo(l3_tables), %g2
	add	%g3, %g2, %g2
	st	%g2, [%fp-60]
	ld	[%fp-60], %g2
	st	%g2, [%fp-56]
	ld	[%fp-56], %g2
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
	ld	[%fp+68], %g1
	sll	%g1, 10, %g1
	add	%g2, %g1, %g2
	ld	[%fp+68], %g1
	sll	%g1, 8, %g3
	sethi	%hi(l2_tables), %g1
	or	%g1, %lo(l2_tables), %g1
	add	%g3, %g1, %g1
	st	%g1, [%fp-52]
	ld	[%fp-52], %g1
	st	%g1, [%fp-48]
	ld	[%fp-48], %g1
	srl	%g1, 6, %g1
	sll	%g1, 2, %g1
	or	%g1, 1, %g1
	st	%g2, [%fp-40]
	st	%g1, [%fp-44]
	st	%g0, [%fp-36]
	b	.LL444
	 nop
.LL445:
	ld	[%fp-36], %g1
	sll	%g1, 2, %g1
	ld	[%fp-40], %g2
	add	%g2, %g1, %g1
	st	%g0, [%g1]
	ld	[%fp-36], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-36]
.LL444:
	ld	[%fp-36], %g1
	cmp	%g1, 255
	ble	.LL445
	 nop
	st	%g0, [%fp-24]
	mov	3, %g1
	st	%g1, [%fp-28]
	mov	1, %g1
	st	%g1, [%fp-32]
	ld	[%fp-24], %g1
	srl	%g1, 12, %g1
	sll	%g1, 8, %g2
	ld	[%fp-32], %g1
	cmp	%g1, 0
	be	.LL446
	 nop
	mov	128, %g1
	b	.LL447
	 nop
.LL446:
	mov	0, %g1
.LL447:
	or	%g2, %g1, %g2
	ld	[%fp-28], %g1
	sll	%g1, 2, %g1
	or	%g2, %g1, %g1
	or	%g1, 2, %g1
	mov	%g1, %g2
	ld	[%fp-40], %g1
	st	%g2, [%g1]
	ld	[%fp-40], %g1
	add	%g1, 60, %g2
	sethi	%hi(251658240), %g1
	st	%g1, [%fp-12]
	mov	3, %g1
	st	%g1, [%fp-16]
	mov	1, %g1
	st	%g1, [%fp-20]
	ld	[%fp-12], %g1
	srl	%g1, 12, %g1
	sll	%g1, 8, %g3
	ld	[%fp-20], %g1
	cmp	%g1, 0
	be	.LL448
	 nop
	mov	128, %g1
	b	.LL449
	 nop
.LL448:
	mov	0, %g1
.LL449:
	or	%g3, %g1, %g3
	ld	[%fp-16], %g1
	sll	%g1, 2, %g1
	or	%g3, %g1, %g1
	or	%g1, 2, %g1
	st	%g1, [%g2]
	ld	[%fp-40], %g1
	add	%g1, 64, %g1
	ld	[%fp-44], %g2
	st	%g2, [%g1]
	ld	[%fp+68], %g1
	ld	[%fp+68], %g2
	sll	%g2, 10, %g3
	sethi	%hi(l1_tables), %g2
	or	%g2, %lo(l1_tables), %g2
	add	%g3, %g2, %g2
	st	%g2, [%fp-8]
	ld	[%fp-8], %g2
	st	%g2, [%fp-4]
	ld	[%fp-4], %g2
	srl	%g2, 6, %g2
	sll	%g2, 2, %g2
	or	%g2, 1, %g2
	mov	%g2, %g3
	sethi	%hi(context_table), %g2
	or	%g2, %lo(context_table), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	restore
	jmp	%o7+8
	 nop
	.size	build_context, .-build_context
	.align 4
	.type	map_page, #function
	.proc	020
map_page:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	st	%i3, [%fp+80]
	ld	[%fp+68], %o5
	ld	[%fp+72], %g1
	srl	%g1, 12, %g1
	and	%g1, 63, %g4
	ld	[%fp+76], %g1
	st	%g1, [%fp-4]
	ld	[%fp+80], %g1
	st	%g1, [%fp-8]
	mov	1, %g1
	st	%g1, [%fp-12]
	ld	[%fp-4], %g1
	srl	%g1, 12, %g1
	sll	%g1, 8, %g2
	ld	[%fp-12], %g1
	cmp	%g1, 0
	be	.LL452
	 nop
	mov	128, %g1
	b	.LL453
	 nop
.LL452:
	mov	0, %g1
.LL453:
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
	restore
	jmp	%o7+8
	 nop
	.size	map_page, .-map_page
	.align 4
	.type	write_pte, #function
	.proc	020
write_pte:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	st	%i3, [%fp+80]
	ld	[%fp+76], %g1
	st	%g1, [%fp-4]
	ld	[%fp+80], %g1
	st	%g1, [%fp-8]
	mov	1, %g1
	st	%g1, [%fp-12]
	ld	[%fp-4], %g1
	srl	%g1, 12, %g1
	sll	%g1, 8, %g2
	ld	[%fp-12], %g1
	cmp	%g1, 0
	be	.LL456
	 nop
	mov	128, %g1
	b	.LL457
	 nop
.LL456:
	mov	0, %g1
.LL457:
	or	%g2, %g1, %g2
	ld	[%fp-8], %g1
	sll	%g1, 2, %g1
	or	%g2, %g1, %g1
	or	%g1, 2, %g1
	mov	%g1, %g2
	sethi	%hi(l3_tables), %g1
	or	%g1, %lo(l3_tables), %g3
	ld	[%fp+68], %g1
	sll	%g1, 6, %g4
	ld	[%fp+72], %g1
	srl	%g1, 12, %g1
	and	%g1, 63, %g1
	add	%g4, %g1, %g1
	sll	%g1, 2, %g1
	add	%g3, %g1, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	__ajit_store_word_mmu_bypass__, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	write_pte, .-write_pte
	.align 4
	.type	read_pte, #function
	.proc	016
read_pte:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	sethi	%hi(l3_tables), %g1
	or	%g1, %lo(l3_tables), %g2
	ld	[%fp+68], %g1
	sll	%g1, 6, %g3
	ld	[%fp+72], %g1
	srl	%g1, 12, %g1
	and	%g1, 63, %g1
	add	%g3, %g1, %g1
	sll	%g1, 2, %g1
	add	%g2, %g1, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	read_pte, .-read_pte
	.align 4
	.type	start_mmu_on_every_core, #function
	.proc	020
start_mmu_on_every_core:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	mov	1, %g1
	st	%g1, [%fp-16]
	ld	[%fp+68], %g1
	cmp	%g1, 0
	bne	.LL462
	 nop
	mov	0, %o0
	call	build_context, 0
	 nop
.LL462:
	call	omp_get_num_procs, 0
	 nop
	mov	%o0, %g1
	ld	[%fp+68], %g2
	st	%g2, [%fp-12]
	ld	[%fp+72], %g2
	st	%g2, [%fp-8]
	ld	[%fp-16], %g2
	st	%g2, [%fp-4]
	add	%fp, -12, %g2
	sethi	%hi(start_mmu_on_every_core.omp_fn.14), %g3
	or	%g3, %lo(start_mmu_on_every_core.omp_fn.14), %o0
	mov	%g2, %o1
	mov	%g1, %o2
	call	GOMP_parallel_start, 0
	 nop
	add	%fp, -12, %g1
	mov	%g1, %o0
	call	start_mmu_on_every_core.omp_fn.14, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	ld	[%fp-12], %g1
	st	%g1, [%fp+68]
	ld	[%fp-8], %g1
	st	%g1, [%fp+72]
	ld	[%fp-4], %g1
	st	%g1, [%fp-16]
	ld	[%fp-16], %g1
	cmp	%g1, 0
	bne	.LL464
	 nop
	sethi	%hi(-1160730624), %g1
	or	%g1, 513, %o0
	mov	0, %o1
	call	omp_end_program, 0
	 nop
.LL464:
	restore
	jmp	%o7+8
	 nop
	.size	start_mmu_on_every_core, .-start_mmu_on_every_core
	.section	".data"
	.align 4
	.type	generator, #object
	.size	generator, 4
generator:
	.long	-2145608618
	.section	".text"
	.align 4
	.type	next_random, #function
	.proc	016
next_random:
	save	%sp, -96, %sp
	sethi	%hi(generator), %g1
	or	%g1, %lo(generator), %g1
	ld	[%g1], %g1
	sll	%g1, 13, %g2
	sethi	%hi(generator), %g1
	or	%g1, %lo(generator), %g1
	ld	[%g1], %g1
	xor	%g2, %g1, %g2
	sethi	%hi(generator), %g1
	or	%g1, %lo(generator), %g1
	st	%g2, [%g1]
	sethi	%hi(generator), %g1
	or	%g1, %lo(generator), %g1
	ld	[%g1], %g1
	srl	%g1, 17, %g2
	sethi	%hi(generator), %g1
	or	%g1, %lo(generator), %g1
	ld	[%g1], %g1
	xor	%g2, %g1, %g2
	sethi	%hi(generator), %g1
	or	%g1, %lo(generator), %g1
	st	%g2, [%g1]
	sethi	%hi(generator), %g1
	or	%g1, %lo(generator), %g1
	ld	[%g1], %g1
	sll	%g1, 5, %g2
	sethi	%hi(generator), %g1
	or	%g1, %lo(generator), %g1
	ld	[%g1], %g1
	xor	%g2, %g1, %g2
	sethi	%hi(generator), %g1
	or	%g1, %lo(generator), %g1
	st	%g2, [%g1]
	sethi	%hi(generator), %g1
	or	%g1, %lo(generator), %g1
	ld	[%g1], %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	next_random, .-next_random
	.align 4
	.type	random_below, #function
	.proc	016
random_below:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	call	next_random, 0
	 nop
	mov	%o0, %g1
	wr	%g0, 0, %y
	ld	[%fp+68], %g3
	nop
	nop
	udiv	%g1, %g3, %g3
	ld	[%fp+68], %g2
	smul	%g3, %g2, %g2
	sub	%g1, %g2, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	random_below, .-random_below
	.align 4
	.type	delay, #function
	.proc	020
delay:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+68], %g2
	sethi	%hi(-1640531968), %g1
	or	%g1, 433, %g1
	smul	%g2, %g1, %l0
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %g1
	add	%g1, 1, %g2
	sethi	%hi(39936), %g1
	or	%g1, 567, %g1
	smul	%g2, %g1, %g1
	xor	%l0, %g1, %g2
	ld	[%fp+72], %g1
	smul	%g1, 97, %g1
	xor	%g2, %g1, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	srl	%g1, 15, %g2
	ld	[%fp-4], %g1
	xor	%g2, %g1, %g1
	and	%g1, 63, %g1
	st	%g1, [%fp-8]
	b	.LL470
	 nop
.LL471:
	ld	[%fp-8], %g1
	add	%g1, -1, %g1
	st	%g1, [%fp-8]
.LL470:
	ld	[%fp-8], %g1
	cmp	%g1, 0
	bne	.LL471
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	delay, .-delay
	.local	all_right
	.common	all_right,32,4
	.local	hits
	.common	hits,800,4
	.local	sequence
	.common	sequence,800,4
	.local	filled
	.common	filled,4,4
	.local	stage_values
	.common	stage_values,800,4
	.section	".tbss",#alloc,#write,#tls
	.align 4
	.type	kept, #object
	.size	kept, 4
kept:
	.skip	4
	.local	lock
	.common	lock,4,4
	.local	nest_lock
	.common	nest_lock,12,4
	.section	".text"
	.align 4
	.type	set_random_schedule, #function
	.proc	020
set_random_schedule:
	save	%sp, -104, %sp
	mov	3, %o0
	call	random_below, 0
	 nop
	mov	%o0, %g1
	sethi	%hi(kinds.3140), %g2
	or	%g2, %lo(kinds.3140), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	cmp	%g1, 1
	bne	.LL474
	 nop
	mov	2, %o0
	call	random_below, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL475
	 nop
.LL474:
	mov	9, %o0
	call	random_below, 0
	 nop
	mov	%o0, %g1
	add	%g1, 1, %g1
	b	.LL476
	 nop
.LL475:
	mov	0, %g1
.LL476:
	ld	[%fp-4], %o0
	mov	%g1, %o1
	call	omp_set_schedule, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	set_random_schedule, .-set_random_schedule
	.align 4
	.type	loops, #function
	.proc	020
loops:
	save	%sp, -168, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	mov	200, %o0
	call	random_below, 0
	 nop
	mov	%o0, %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-44]
	mov	2, %o0
	call	random_below, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-40]
	st	%g0, [%fp-32]
	st	%g0, [%fp-28]
	call	set_random_schedule, 0
	 nop
	st	%g0, [%fp-36]
	b	.LL479
	 nop
.LL480:
	ld	[%fp-36], %g1
	sethi	%hi(hits), %g2
	or	%g2, %lo(hits), %g2
	sll	%g1, 2, %g1
	st	%g0, [%g2+%g1]
	ld	[%fp-36], %g1
	mov	%g1, %g2
	add	%g2, %g2, %g2
	add	%g2, %g1, %g1
	ld	[%fp-28], %g2
	add	%g2, %g1, %g1
	st	%g1, [%fp-28]
	ld	[%fp-36], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-36]
.LL479:
	ld	[%fp-36], %g2
	ld	[%fp-44], %g1
	cmp	%g2, %g1
	bl	.LL480
	 nop
	ld	[%fp-40], %g1
	cmp	%g1, 0
	be	.LL481
	 nop
	ld	[%fp-32], %g1
	st	%g1, [%fp-60]
	ld	[%fp+68], %g1
	st	%g1, [%fp-68]
	ld	[%fp-44], %g1
	st	%g1, [%fp-64]
	ld	[%fp+72], %g1
	add	%fp, -68, %g2
	sethi	%hi(loops.omp_fn.12), %g3
	or	%g3, %lo(loops.omp_fn.12), %o0
	mov	%g2, %o1
	mov	%g1, %o2
	call	GOMP_parallel_start, 0
	 nop
	add	%fp, -68, %g1
	mov	%g1, %o0
	call	loops.omp_fn.12, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	ld	[%fp-60], %g1
	st	%g1, [%fp-32]
	ld	[%fp-68], %g1
	st	%g1, [%fp+68]
	ld	[%fp-64], %g1
	st	%g1, [%fp-44]
	b	.LL482
	 nop
.LL481:
	ld	[%fp-32], %g1
	st	%g1, [%fp-48]
	ld	[%fp+68], %g1
	st	%g1, [%fp-56]
	ld	[%fp-44], %g1
	st	%g1, [%fp-52]
	ld	[%fp+72], %g1
	add	%fp, -56, %g2
	sethi	%hi(loops.omp_fn.13), %g3
	or	%g3, %lo(loops.omp_fn.13), %o0
	mov	%g2, %o1
	mov	%g1, %o2
	call	GOMP_parallel_start, 0
	 nop
	add	%fp, -56, %g1
	mov	%g1, %o0
	call	loops.omp_fn.13, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	ld	[%fp-48], %g1
	st	%g1, [%fp-32]
	ld	[%fp-56], %g1
	st	%g1, [%fp+68]
	ld	[%fp-52], %g1
	st	%g1, [%fp-44]
.LL482:
	ld	[%fp-32], %g2
	ld	[%fp-28], %g1
	cmp	%g2, %g1
	be	.LL483
	 nop
	sethi	%hi(all_right), %g1
	or	%g1, %lo(all_right), %g1
	st	%g0, [%g1]
.LL483:
	st	%g0, [%fp-36]
	b	.LL484
	 nop
.LL486:
	ld	[%fp-36], %g1
	sethi	%hi(hits), %g2
	or	%g2, %lo(hits), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	cmp	%g1, 1
	be	.LL485
	 nop
	sethi	%hi(all_right), %g1
	or	%g1, %lo(all_right), %g1
	st	%g0, [%g1]
.LL485:
	ld	[%fp-36], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-36]
.LL484:
	ld	[%fp-36], %g2
	ld	[%fp-44], %g1
	cmp	%g2, %g1
	bl	.LL486
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	loops, .-loops
	.align 4
	.type	ordered_loop, #function
	.proc	020
ordered_loop:
	save	%sp, -136, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	mov	200, %o0
	call	random_below, 0
	 nop
	mov	%o0, %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-28]
	mov	6, %o0
	call	random_below, 0
	 nop
	mov	%o0, %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-24]
	st	%g0, [%fp-16]
	call	set_random_schedule, 0
	 nop
	sethi	%hi(filled), %g1
	or	%g1, %lo(filled), %g1
	st	%g0, [%g1]
	ld	[%fp+68], %g1
	st	%g1, [%fp-40]
	ld	[%fp-28], %g1
	st	%g1, [%fp-36]
	ld	[%fp-24], %g1
	st	%g1, [%fp-32]
	ld	[%fp+72], %g1
	add	%fp, -40, %g2
	sethi	%hi(ordered_loop.omp_fn.11), %g3
	or	%g3, %lo(ordered_loop.omp_fn.11), %o0
	mov	%g2, %o1
	mov	%g1, %o2
	call	GOMP_parallel_start, 0
	 nop
	add	%fp, -40, %g1
	mov	%g1, %o0
	call	ordered_loop.omp_fn.11, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	ld	[%fp-40], %g1
	st	%g1, [%fp+68]
	ld	[%fp-36], %g1
	st	%g1, [%fp-28]
	ld	[%fp-32], %g1
	st	%g1, [%fp-24]
	st	%g0, [%fp-20]
	b	.LL489
	 nop
.LL491:
	ld	[%fp-20], %g1
	sra	%g1, 31, %g2
	wr	%g2, 0, %y
	ld	[%fp-24], %g2
	nop
	nop
	sdiv	%g1, %g2, %g3
	ld	[%fp-24], %g2
	smul	%g3, %g2, %g2
	sub	%g1, %g2, %g1
	cmp	%g1, 0
	be	.LL490
	 nop
	ld	[%fp-16], %g1
	sethi	%hi(sequence), %g2
	or	%g2, %lo(sequence), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g2
	ld	[%fp-20], %g1
	xor	%g2, %g1, %g1
	subcc	%g0, %g1, %g0
	addx	%g0, 0, %g1
	ld	[%fp-16], %g2
	add	%g2, 1, %g2
	st	%g2, [%fp-16]
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL490
	 nop
	sethi	%hi(all_right), %g1
	or	%g1, %lo(all_right), %g1
	st	%g0, [%g1+4]
.LL490:
	ld	[%fp-20], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-20]
.LL489:
	ld	[%fp-20], %g2
	ld	[%fp-28], %g1
	cmp	%g2, %g1
	bl	.LL491
	 nop
	sethi	%hi(filled), %g1
	or	%g1, %lo(filled), %g1
	ld	[%g1], %g2
	ld	[%fp-16], %g1
	cmp	%g2, %g1
	be	.LL493
	 nop
	sethi	%hi(all_right), %g1
	or	%g1, %lo(all_right), %g1
	st	%g0, [%g1+4]
.LL493:
	restore
	jmp	%o7+8
	 nop
	.size	ordered_loop, .-ordered_loop
	.align 4
	.type	chain_of_work_shares, #function
	.proc	020
chain_of_work_shares:
	save	%sp, -160, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	mov	24, %o0
	call	random_below, 0
	 nop
	mov	%o0, %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-28]
	mov	40, %o0
	call	random_below, 0
	 nop
	mov	%o0, %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-24]
	st	%g0, [%fp-56]
	st	%g0, [%fp-60]
	st	%g0, [%fp-64]
	call	set_random_schedule, 0
	 nop
	ld	[%fp+68], %g1
	st	%g1, [%fp-52]
	ld	[%fp-28], %g1
	st	%g1, [%fp-48]
	ld	[%fp-24], %g1
	st	%g1, [%fp-44]
	add	%fp, -56, %g1
	st	%g1, [%fp-40]
	add	%fp, -60, %g1
	st	%g1, [%fp-36]
	add	%fp, -64, %g1
	st	%g1, [%fp-32]
	ld	[%fp+72], %g1
	add	%fp, -52, %g2
	sethi	%hi(chain_of_work_shares.omp_fn.10), %g3
	or	%g3, %lo(chain_of_work_shares.omp_fn.10), %o0
	mov	%g2, %o1
	mov	%g1, %o2
	call	GOMP_parallel_start, 0
	 nop
	add	%fp, -52, %g1
	mov	%g1, %o0
	call	chain_of_work_shares.omp_fn.10, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	ld	[%fp-52], %g1
	st	%g1, [%fp+68]
	ld	[%fp-48], %g1
	st	%g1, [%fp-28]
	ld	[%fp-44], %g1
	st	%g1, [%fp-24]
	ld	[%fp-28], %g1
	add	%g1, 2, %g1
	sra	%g1, 31, %g3
	wr	%g3, 0, %y
	nop
	nop
	nop
	sdiv	%g1, 3, %g2
	ld	[%fp-56], %g1
	cmp	%g2, %g1
	bne	.LL495
	 nop
	ld	[%fp-28], %g1
	add	%g1, 1, %g1
	sra	%g1, 31, %g3
	wr	%g3, 0, %y
	nop
	nop
	nop
	sdiv	%g1, 3, %g2
	ld	[%fp-24], %g1
	smul	%g2, %g1, %g2
	ld	[%fp-60], %g1
	cmp	%g2, %g1
	bne	.LL495
	 nop
	ld	[%fp-28], %g1
	sra	%g1, 31, %g2
	wr	%g2, 0, %y
	nop
	nop
	nop
	sdiv	%g1, 3, %g1
	add	%g1, %g1, %g1
	mov	%g1, %g2
	ld	[%fp-64], %g1
	cmp	%g2, %g1
	be	.LL497
	 nop
.LL495:
	sethi	%hi(all_right), %g1
	or	%g1, %lo(all_right), %g1
	st	%g0, [%g1+8]
.LL497:
	restore
	jmp	%o7+8
	 nop
	.size	chain_of_work_shares, .-chain_of_work_shares
	.align 4
	.type	counters, #function
	.proc	020
counters:
	save	%sp, -152, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	mov	30, %o0
	call	random_below, 0
	 nop
	mov	%o0, %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	st	%g0, [%fp-40]
	st	%g0, [%fp-44]
	st	%g0, [%fp-48]
	st	%g0, [%fp-52]
	st	%g0, [%fp-56]
	ld	[%fp+68], %g1
	st	%g1, [%fp-36]
	ld	[%fp-8], %g1
	st	%g1, [%fp-32]
	ld	[%fp-40], %g1
	st	%g1, [%fp-28]
	ld	[%fp-44], %g1
	st	%g1, [%fp-24]
	add	%fp, -48, %g1
	st	%g1, [%fp-20]
	ld	[%fp-52], %g1
	st	%g1, [%fp-16]
	ld	[%fp-56], %g1
	st	%g1, [%fp-12]
	ld	[%fp+72], %g1
	add	%fp, -36, %g2
	sethi	%hi(counters.omp_fn.9), %g3
	or	%g3, %lo(counters.omp_fn.9), %o0
	mov	%g2, %o1
	mov	%g1, %o2
	call	GOMP_parallel_start, 0
	 nop
	add	%fp, -36, %g1
	mov	%g1, %o0
	call	counters.omp_fn.9, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	ld	[%fp-36], %g1
	st	%g1, [%fp+68]
	ld	[%fp-32], %g1
	st	%g1, [%fp-8]
	ld	[%fp-28], %g1
	st	%g1, [%fp-40]
	ld	[%fp-24], %g1
	st	%g1, [%fp-44]
	ld	[%fp-16], %g1
	st	%g1, [%fp-52]
	ld	[%fp-12], %g1
	st	%g1, [%fp-56]
	ld	[%fp+72], %g2
	ld	[%fp-8], %g1
	smul	%g2, %g1, %g2
	ld	[%fp-40], %g1
	cmp	%g2, %g1
	bne	.LL499
	 nop
	ld	[%fp+72], %g2
	ld	[%fp-8], %g1
	smul	%g2, %g1, %g2
	ld	[%fp-44], %g1
	cmp	%g2, %g1
	bne	.LL499
	 nop
	ld	[%fp+72], %g2
	ld	[%fp-8], %g1
	smul	%g2, %g1, %g2
	ld	[%fp-48], %g1
	cmp	%g2, %g1
	bne	.LL499
	 nop
	ld	[%fp+72], %g2
	ld	[%fp-8], %g1
	smul	%g2, %g1, %g2
	ld	[%fp-52], %g1
	cmp	%g2, %g1
	bne	.LL499
	 nop
	ld	[%fp+72], %g2
	ld	[%fp-8], %g1
	smul	%g2, %g1, %g2
	ld	[%fp-56], %g1
	cmp	%g2, %g1
	be	.LL501
	 nop
.LL499:
	sethi	%hi(all_right), %g1
	or	%g1, %lo(all_right), %g1
	st	%g0, [%g1+12]
.LL501:
	restore
	jmp	%o7+8
	 nop
	.size	counters, .-counters
	.align 4
	.type	barriers, #function
	.proc	020
barriers:
	save	%sp, -136, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	mov	8, %o0
	call	random_below, 0
	 nop
	mov	%o0, %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-16]
	st	%g0, [%fp-40]
	ld	[%fp+68], %g1
	st	%g1, [%fp-36]
	ld	[%fp+72], %g1
	st	%g1, [%fp-32]
	ld	[%fp-16], %g1
	st	%g1, [%fp-28]
	add	%fp, -40, %g1
	st	%g1, [%fp-24]
	ld	[%fp+72], %g1
	add	%fp, -36, %g2
	sethi	%hi(barriers.omp_fn.7), %g3
	or	%g3, %lo(barriers.omp_fn.7), %o0
	mov	%g2, %o1
	mov	%g1, %o2
	call	GOMP_parallel_start, 0
	 nop
	add	%fp, -36, %g1
	mov	%g1, %o0
	call	barriers.omp_fn.7, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	ld	[%fp-36], %g1
	st	%g1, [%fp+68]
	ld	[%fp-32], %g1
	st	%g1, [%fp+72]
	ld	[%fp-28], %g1
	st	%g1, [%fp-16]
	ld	[%fp+68], %g1
	st	%g1, [%fp-20]
	ld	[%fp+72], %g1
	add	%fp, -20, %g2
	sethi	%hi(barriers.omp_fn.8), %g3
	or	%g3, %lo(barriers.omp_fn.8), %o0
	mov	%g2, %o1
	mov	%g1, %o2
	call	GOMP_parallel_start, 0
	 nop
	add	%fp, -20, %g1
	mov	%g1, %o0
	call	barriers.omp_fn.8, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	ld	[%fp-20], %g1
	st	%g1, [%fp+68]
	restore
	jmp	%o7+8
	 nop
	.size	barriers, .-barriers
	.align 4
	.type	fibonacci, #function
	.proc	04
fibonacci:
	save	%sp, -128, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	cmp	%g1, 1
	bg	.LL505
	 nop
	ld	[%fp+68], %g1
	b	.LL506
	 nop
.LL505:
	ld	[%fp+68], %g1
	st	%g1, [%fp-12]
	add	%fp, -20, %g1
	st	%g1, [%fp-16]
	add	%fp, -16, %g1
	st	%g0, [%sp+92]
	sethi	%hi(fibonacci.omp_fn.5), %g2
	or	%g2, %lo(fibonacci.omp_fn.5), %o0
	mov	%g1, %o1
	mov	0, %o2
	mov	8, %o3
	mov	4, %o4
	mov	1, %o5
	call	GOMP_task, 0
	 nop
	ld	[%fp+68], %g1
	st	%g1, [%fp-4]
	add	%fp, -24, %g1
	st	%g1, [%fp-8]
	add	%fp, -8, %g1
	st	%g0, [%sp+92]
	sethi	%hi(fibonacci.omp_fn.6), %g2
	or	%g2, %lo(fibonacci.omp_fn.6), %o0
	mov	%g1, %o1
	mov	0, %o2
	mov	8, %o3
	mov	4, %o4
	mov	1, %o5
	call	GOMP_task, 0
	 nop
	call	GOMP_taskwait, 0
	 nop
	ld	[%fp-24], %g1
	ld	[%fp-20], %g2
	add	%g2, %g1, %g1
.LL506:
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	fibonacci, .-fibonacci
	.align 4
	.type	nesting_and_tasks, #function
	.proc	020
nesting_and_tasks:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	mov	8, %o0
	call	random_below, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	st	%g1, [%fp-12]
	ld	[%fp+72], %g1
	add	%fp, -12, %g2
	sethi	%hi(nesting_and_tasks.omp_fn.3), %g3
	or	%g3, %lo(nesting_and_tasks.omp_fn.3), %o0
	mov	%g2, %o1
	mov	%g1, %o2
	call	GOMP_parallel_start, 0
	 nop
	add	%fp, -12, %g1
	mov	%g1, %o0
	call	nesting_and_tasks.omp_fn.3, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	ld	[%fp-12], %g1
	st	%g1, [%fp-8]
	restore
	jmp	%o7+8
	 nop
	.size	nesting_and_tasks, .-nesting_and_tasks
	.align 4
	.type	loops_in_a_row, #function
	.proc	020
loops_in_a_row:
	save	%sp, -136, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	mov	200, %o0
	call	random_below, 0
	 nop
	mov	%o0, %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-24]
	call	set_random_schedule, 0
	 nop
	st	%g0, [%fp-16]
	b	.LL511
	 nop
.LL512:
	ld	[%fp-16], %g1
	sethi	%hi(stage_values), %g2
	or	%g2, %lo(stage_values), %g2
	sll	%g1, 2, %g1
	ld	[%fp-16], %g3
	st	%g3, [%g2+%g1]
	ld	[%fp-16], %g1
	sethi	%hi(expected.3402), %g2
	or	%g2, %lo(expected.3402), %g2
	sll	%g1, 2, %g1
	ld	[%fp-16], %g3
	st	%g3, [%g2+%g1]
	ld	[%fp-16], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-16]
.LL511:
	ld	[%fp-16], %g2
	ld	[%fp-24], %g1
	cmp	%g2, %g1
	bl	.LL512
	 nop
	st	%g0, [%fp-20]
	b	.LL513
	 nop
.LL516:
	ld	[%fp+68], %g1
	st	%g1, [%fp-36]
	ld	[%fp-24], %g1
	st	%g1, [%fp-32]
	ld	[%fp-20], %g1
	st	%g1, [%fp-28]
	ld	[%fp+72], %g1
	add	%fp, -36, %g2
	sethi	%hi(loops_in_a_row.omp_fn.2), %g3
	or	%g3, %lo(loops_in_a_row.omp_fn.2), %o0
	mov	%g2, %o1
	mov	%g1, %o2
	call	GOMP_parallel_start, 0
	 nop
	add	%fp, -36, %g1
	mov	%g1, %o0
	call	loops_in_a_row.omp_fn.2, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	ld	[%fp-36], %g1
	st	%g1, [%fp+68]
	ld	[%fp-32], %g1
	st	%g1, [%fp-24]
	ld	[%fp-28], %g1
	st	%g1, [%fp-20]
	st	%g0, [%fp-16]
	b	.LL514
	 nop
.LL515:
	ld	[%fp-16], %g4
	ld	[%fp-16], %g1
	sethi	%hi(expected.3402), %g2
	or	%g2, %lo(expected.3402), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	mov	%g1, %g2
	add	%g2, %g2, %g2
	add	%g2, %g1, %g2
	ld	[%fp-20], %g1
	add	%g2, %g1, %g3
	sethi	%hi(expected.3402), %g1
	or	%g1, %lo(expected.3402), %g2
	sll	%g4, 2, %g1
	st	%g3, [%g2+%g1]
	ld	[%fp-16], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-16]
.LL514:
	ld	[%fp-16], %g2
	ld	[%fp-24], %g1
	cmp	%g2, %g1
	bl	.LL515
	 nop
	ld	[%fp-20], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-20]
.LL513:
	ld	[%fp-20], %g1
	cmp	%g1, 4
	ble	.LL516
	 nop
	st	%g0, [%fp-16]
	b	.LL517
	 nop
.LL519:
	sethi	%hi(stage_values), %g1
	or	%g1, %lo(stage_values), %g2
	ld	[%fp-16], %g1
	sll	%g1, 2, %g1
	add	%g2, %g1, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g2
	ld	[%fp-16], %g1
	sethi	%hi(expected.3402), %g3
	or	%g3, %lo(expected.3402), %g3
	sll	%g1, 2, %g1
	ld	[%g3+%g1], %g1
	cmp	%g2, %g1
	be	.LL518
	 nop
	sethi	%hi(all_right), %g1
	or	%g1, %lo(all_right), %g1
	st	%g0, [%g1+24]
.LL518:
	ld	[%fp-16], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-16]
.LL517:
	ld	[%fp-16], %g2
	ld	[%fp-24], %g1
	cmp	%g2, %g1
	bl	.LL519
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	loops_in_a_row, .-loops_in_a_row
	.align 4
	.type	test_locks, #function
	.proc	020
test_locks:
	save	%sp, -128, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	mov	40, %o0
	call	random_below, 0
	 nop
	mov	%o0, %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	st	%g0, [%fp-28]
	st	%g0, [%fp-32]
	ld	[%fp+68], %g1
	st	%g1, [%fp-24]
	ld	[%fp-8], %g1
	st	%g1, [%fp-20]
	add	%fp, -28, %g1
	st	%g1, [%fp-16]
	ld	[%fp-32], %g1
	st	%g1, [%fp-12]
	ld	[%fp+72], %g1
	add	%fp, -24, %g2
	sethi	%hi(test_locks.omp_fn.1), %g3
	or	%g3, %lo(test_locks.omp_fn.1), %o0
	mov	%g2, %o1
	mov	%g1, %o2
	call	GOMP_parallel_start, 0
	 nop
	add	%fp, -24, %g1
	mov	%g1, %o0
	call	test_locks.omp_fn.1, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	ld	[%fp-24], %g1
	st	%g1, [%fp+68]
	ld	[%fp-20], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %g1
	st	%g1, [%fp-32]
	ld	[%fp-32], %g2
	ld	[%fp-28], %g1
	cmp	%g2, %g1
	be	.LL523
	 nop
	sethi	%hi(all_right), %g1
	or	%g1, %lo(all_right), %g1
	st	%g0, [%g1+28]
.LL523:
	restore
	jmp	%o7+8
	 nop
	.size	test_locks, .-test_locks
	.local	frames
	.common	frames,24576,4096
	.local	page_locks
	.common	page_locks,12,4
	.local	versions
	.common	versions,12,4
	.local	published
	.common	published,12,4
	.align 4
	.type	move_page, #function
	.proc	020
move_page:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	sll	%g1, 2, %g2
	sethi	%hi(page_locks), %g1
	or	%g1, %lo(page_locks), %g1
	add	%g2, %g1, %g1
	mov	%g1, %o0
	call	omp_set_lock, 0
	 nop
	ld	[%fp+68], %g1
	sll	%g1, 2, %g2
	sethi	%hi(versions), %g1
	or	%g1, %lo(versions), %g1
	add	%g2, %g1, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp+68], %g1
	sethi	%hi(versions), %g2
	or	%g2, %lo(versions), %g2
	sll	%g1, 2, %g1
	ld	[%fp-8], %g3
	st	%g3, [%g2+%g1]
	ld	[%fp+68], %g1
	add	%g1, %g1, %g1
	mov	%g1, %g2
	ld	[%fp-8], %g1
	and	%g1, 1, %g1
	add	%g2, %g1, %g1
	sll	%g1, 12, %g2
	sethi	%hi(frames), %g1
	or	%g1, %lo(frames), %g1
	add	%g2, %g1, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	ld	[%fp-8], %o0
	mov	%g1, %o1
	call	__ajit_store_word_mmu_bypass__, 0
	 nop
	ld	[%fp+68], %g1
	add	%g1, 16, %g1
	sll	%g1, 12, %g2
	sethi	%hi(268435456), %g1
	or	%g2, %g1, %g1
	mov	0, %o0
	mov	%g1, %o1
	ld	[%fp-4], %o2
	mov	3, %o3
	call	write_pte, 0
	 nop
	ld	[%fp+68], %g1
	add	%g1, 16, %g1
	sll	%g1, 12, %g2
	sethi	%hi(268435456), %g1
	or	%g2, %g1, %l0
	call	omp_get_num_procs, 0
	 nop
	mov	%o0, %g1
	mov	%l0, %o0
	mov	0, %o1
	mov	%g1, %o2
	call	tlb_shootdown_page, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	be	.LL525
	 nop
	sethi	%hi(all_right), %g1
	or	%g1, %lo(all_right), %g1
	st	%g0, [%g1+28]
.LL525:
	ld	[%fp+68], %g1
	sethi	%hi(published), %g2
	or	%g2, %lo(published), %g2
	sll	%g1, 2, %g1
	ld	[%fp-8], %g3
	st	%g3, [%g2+%g1]
	ld	[%fp+68], %g1
	sll	%g1, 2, %g2
	sethi	%hi(page_locks), %g1
	or	%g1, %lo(page_locks), %g1
	add	%g2, %g1, %g1
	mov	%g1, %o0
	call	omp_unset_lock, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	move_page, .-move_page
	.align 4
	.type	moving_pages, #function
	.proc	020
moving_pages:
	save	%sp, -144, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	mov	60, %o0
	call	random_below, 0
	 nop
	mov	%o0, %g1
	add	%g1, 20, %g1
	st	%g1, [%fp-32]
	mov	8, %o0
	call	random_below, 0
	 nop
	mov	%o0, %g1
	add	%g1, 3, %g1
	st	%g1, [%fp-28]
	call	set_random_schedule, 0
	 nop
	ld	[%fp+68], %g1
	st	%g1, [%fp-44]
	ld	[%fp-32], %g1
	st	%g1, [%fp-40]
	ld	[%fp-28], %g1
	st	%g1, [%fp-36]
	ld	[%fp+72], %g1
	add	%fp, -44, %g2
	sethi	%hi(moving_pages.omp_fn.0), %g3
	or	%g3, %lo(moving_pages.omp_fn.0), %o0
	mov	%g2, %o1
	mov	%g1, %o2
	call	GOMP_parallel_start, 0
	 nop
	add	%fp, -44, %g1
	mov	%g1, %o0
	call	moving_pages.omp_fn.0, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	ld	[%fp-44], %g1
	st	%g1, [%fp+68]
	ld	[%fp-40], %g1
	st	%g1, [%fp-32]
	ld	[%fp-36], %g1
	st	%g1, [%fp-28]
	restore
	jmp	%o7+8
	 nop
	.size	moving_pages, .-moving_pages
	.align 4
	.global omp_program_main
	.type	omp_program_main, #function
	.proc	04
omp_program_main:
	save	%sp, -120, %sp
	st	%g0, [%fp-24]
	call	omp_get_num_procs, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-12]
	st	%g0, [%fp-16]
	b	.LL530
	 nop
.LL531:
	ld	[%fp-16], %g1
	sethi	%hi(all_right), %g2
	or	%g2, %lo(all_right), %g2
	sll	%g1, 2, %g1
	mov	1, %g3
	st	%g3, [%g2+%g1]
	ld	[%fp-16], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-16]
.LL530:
	ld	[%fp-16], %g1
	cmp	%g1, 7
	ble	.LL531
	 nop
	sethi	%hi(lock), %g1
	or	%g1, %lo(lock), %o0
	call	omp_init_lock, 0
	 nop
	sethi	%hi(nest_lock), %g1
	or	%g1, %lo(nest_lock), %o0
	call	omp_init_nest_lock, 0
	 nop
	mov	0, %o0
	call	build_context, 0
	 nop
	st	%g0, [%fp-8]
	b	.LL532
	 nop
.LL533:
	ld	[%fp-8], %g1
	add	%g1, 16, %g1
	sll	%g1, 12, %g2
	sethi	%hi(268435456), %g1
	or	%g2, %g1, %g2
	ld	[%fp-8], %g1
	sll	%g1, 13, %g3
	sethi	%hi(frames), %g1
	or	%g1, %lo(frames), %g1
	add	%g3, %g1, %g1
	mov	0, %o0
	mov	%g2, %o1
	mov	%g1, %o2
	mov	3, %o3
	call	map_page, 0
	 nop
	ld	[%fp-8], %g1
	sll	%g1, 2, %g2
	sethi	%hi(page_locks), %g1
	or	%g1, %lo(page_locks), %g1
	add	%g2, %g1, %g1
	mov	%g1, %o0
	call	omp_init_lock, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
.LL532:
	ld	[%fp-8], %g1
	cmp	%g1, 2
	ble	.LL533
	 nop
	mov	0, %o0
	mov	1, %o1
	call	start_mmu_on_every_core, 0
	 nop
	st	%g0, [%fp-20]
	b	.LL534
	 nop
.LL545:
	ld	[%fp-12], %g1
	mov	%g1, %o0
	call	random_below, 0
	 nop
	mov	%o0, %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-4]
	ld	[%fp-20], %g1
	and	%g1, 7, %g1
	cmp	%g1, 6
	bgu	.LL535
	 nop
	sll	%g1, 2, %g2
	sethi	%hi(.LL543), %g1
	or	%g1, %lo(.LL543), %g1
	ld	[%g2+%g1], %g1
	jmp	%g1
	 nop
	.section	".rodata"
	.section	".text"
.LL536:
	ld	[%fp-20], %o0
	ld	[%fp-4], %o1
	call	loops, 0
	 nop
	b	.LL544
	 nop
.LL537:
	ld	[%fp-20], %o0
	ld	[%fp-4], %o1
	call	ordered_loop, 0
	 nop
	b	.LL544
	 nop
.LL538:
	ld	[%fp-20], %o0
	ld	[%fp-4], %o1
	call	chain_of_work_shares, 0
	 nop
	b	.LL544
	 nop
.LL539:
	ld	[%fp-20], %o0
	ld	[%fp-4], %o1
	call	counters, 0
	 nop
	b	.LL544
	 nop
.LL540:
	ld	[%fp-20], %o0
	ld	[%fp-4], %o1
	call	barriers, 0
	 nop
	b	.LL544
	 nop
.LL541:
	ld	[%fp-20], %o0
	ld	[%fp-4], %o1
	call	nesting_and_tasks, 0
	 nop
	b	.LL544
	 nop
.LL542:
	ld	[%fp-20], %o0
	ld	[%fp-4], %o1
	call	loops_in_a_row, 0
	 nop
	b	.LL544
	 nop
.LL535:
	ld	[%fp-20], %o0
	ld	[%fp-4], %o1
	call	test_locks, 0
	 nop
	ld	[%fp-20], %o0
	ld	[%fp-4], %o1
	call	moving_pages, 0
	 nop
.LL544:
	ld	[%fp-20], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-20]
.LL534:
	ld	[%fp-20], %g1
	cmp	%g1, 15
	bleu	.LL545
	 nop
	st	%g0, [%fp-16]
	b	.LL546
	 nop
.LL548:
	ld	[%fp-16], %g1
	sethi	%hi(all_right), %g2
	or	%g2, %lo(all_right), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	cmp	%g1, 0
	be	.LL547
	 nop
	mov	1, %g2
	ld	[%fp-16], %g1
	sll	%g2, %g1, %g1
	ld	[%fp-24], %g2
	or	%g2, %g1, %g1
	st	%g1, [%fp-24]
.LL547:
	ld	[%fp-16], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-16]
.LL546:
	ld	[%fp-16], %g1
	cmp	%g1, 7
	ble	.LL548
	 nop
	ld	[%fp-24], %o0
	mov	8, %o1
	call	report, 0
	 nop
	mov	0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.align 4
	.subsection	-1
	.align 4
.LL543:
	.word	.LL536
	.word	.LL537
	.word	.LL538
	.word	.LL539
	.word	.LL540
	.word	.LL541
	.word	.LL542
	.previous
	.size	omp_program_main, .-omp_program_main
	.align 4
	.type	moving_pages.omp_fn.0, #function
	.proc	020
moving_pages.omp_fn.0:
	save	%sp, -120, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	ld	[%g1+4], %g3
	add	%fp, -20, %g2
	add	%fp, -16, %g1
	mov	0, %o0
	mov	%g3, %o1
	mov	1, %o2
	mov	%g2, %o3
	mov	%g1, %o4
	call	GOMP_loop_runtime_start, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL551
	 nop
.LL555:
	ld	[%fp-20], %g1
	st	%g1, [%fp-12]
	ld	[%fp-16], %l0
.LL554:
	ld	[%fp-12], %g1
	mov	%g1, %g2
	sll	%g2, 2, %g2
	add	%g2, %g1, %g2
	sra	%g2, 31, %g1
	wr	%g1, 0, %y
	nop
	nop
	nop
	sdiv	%g2, 3, %g3
	mov	%g3, %g1
	add	%g1, %g1, %g1
	add	%g1, %g3, %g1
	sub	%g2, %g1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %g1
	ld	[%fp+68], %g2
	ld	[%g2], %g2
	mov	%g2, %o0
	mov	%g1, %o1
	call	delay, 0
	 nop
	ld	[%fp+68], %g1
	ld	[%g1+8], %g2
	ld	[%fp-12], %g1
	sra	%g1, 31, %g4
	wr	%g4, 0, %y
	nop
	nop
	nop
	sdiv	%g1, %g2, %g3
	smul	%g3, %g2, %g2
	sub	%g1, %g2, %g1
	cmp	%g1, 0
	be	.LL552
	 nop
	b	.LL558
	 nop
.LL556:
	ld	[%fp-12], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-12]
	ld	[%fp-12], %g1
	cmp	%g1, %l0
	bl	.LL554
	 nop
	add	%fp, -20, %g2
	add	%fp, -16, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_runtime_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL555
	 nop
	b	.LL551
	 nop
.LL558:
	ld	[%fp-8], %g1
	sll	%g1, 2, %g2
	sethi	%hi(published), %g1
	or	%g1, %lo(published), %g1
	add	%g2, %g1, %g1
	mov	%g1, %o0
	call	read_shared, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	add	%g1, 16, %g1
	sll	%g1, 12, %g2
	sethi	%hi(268435456), %g1
	or	%g2, %g1, %g1
	ld	[%g1], %g2
	ld	[%fp-4], %g1
	cmp	%g2, %g1
	bgeu	.LL556
	 nop
	sethi	%hi(all_right), %g1
	or	%g1, %lo(all_right), %g1
	st	%g0, [%g1+28]
	b	.LL556
	 nop
.LL552:
	ld	[%fp-8], %o0
	call	move_page, 0
	 nop
	b	.LL556
	 nop
.LL551:
	call	GOMP_loop_end_nowait, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	moving_pages.omp_fn.0, .-moving_pages.omp_fn.0
	.align 4
	.type	test_locks.omp_fn.1, #function
	.proc	020
test_locks.omp_fn.1:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%g0, [%fp-4]
.LL562:
	ld	[%fp+68], %g1
	ld	[%g1+4], %g1
	ld	[%fp-4], %g2
	cmp	%g2, %g1
	bge	.LL565
	 nop
.LL560:
	ld	[%fp-4], %g1
	ld	[%fp+68], %g2
	ld	[%g2], %g2
	mov	%g2, %o0
	mov	%g1, %o1
	call	delay, 0
	 nop
	sethi	%hi(lock), %g1
	or	%g1, %lo(lock), %o0
	call	omp_test_lock, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL561
	 nop
.LL563:
	ld	[%fp-4], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-4]
	b	.LL562
	 nop
.LL561:
	ld	[%fp+68], %g1
	ld	[%g1+12], %g1
	add	%g1, 1, %g2
	ld	[%fp+68], %g1
	st	%g2, [%g1+12]
	sethi	%hi(lock), %g1
	or	%g1, %lo(lock), %o0
	call	omp_unset_lock, 0
	 nop
	ld	[%fp+68], %g1
	ld	[%g1+8], %l0
	call	GOMP_atomic_start, 0
	 nop
	ld	[%l0], %g1
	add	%g1, 1, %g1
	st	%g1, [%l0]
	call	GOMP_atomic_end, 0
	 nop
	b	.LL563
	 nop
.LL565:
	restore
	jmp	%o7+8
	 nop
	.size	test_locks.omp_fn.1, .-test_locks.omp_fn.1
	.local	expected.3402
	.common	expected.3402,800,4
	.align 4
	.type	loops_in_a_row.omp_fn.2, #function
	.proc	020
loops_in_a_row.omp_fn.2:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	ld	[%g1+4], %g3
	add	%fp, -12, %g2
	add	%fp, -8, %g1
	mov	0, %o0
	mov	%g3, %o1
	mov	1, %o2
	mov	%g2, %o3
	mov	%g1, %o4
	call	GOMP_loop_runtime_start, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL567
	 nop
.LL569:
	ld	[%fp-12], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %l0
.LL568:
	ld	[%fp-4], %g1
	ld	[%fp+68], %g2
	ld	[%g2], %g2
	mov	%g2, %o0
	mov	%g1, %o1
	call	delay, 0
	 nop
	ld	[%fp-4], %g4
	ld	[%fp-4], %g1
	sethi	%hi(stage_values), %g2
	or	%g2, %lo(stage_values), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	mov	%g1, %g2
	add	%g2, %g2, %g2
	add	%g2, %g1, %g2
	ld	[%fp+68], %g1
	ld	[%g1+8], %g1
	add	%g2, %g1, %g3
	sethi	%hi(stage_values), %g1
	or	%g1, %lo(stage_values), %g2
	sll	%g4, 2, %g1
	st	%g3, [%g2+%g1]
	ld	[%fp-4], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	cmp	%g1, %l0
	bl	.LL568
	 nop
	add	%fp, -12, %g2
	add	%fp, -8, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_runtime_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL569
	 nop
.LL567:
	call	GOMP_loop_end_nowait, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	loops_in_a_row.omp_fn.2, .-loops_in_a_row.omp_fn.2
	.align 4
	.type	nesting_and_tasks.omp_fn.3, #function
	.proc	020
nesting_and_tasks.omp_fn.3:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	sethi	%hi(nesting_and_tasks.omp_fn.4), %g1
	or	%g1, %lo(nesting_and_tasks.omp_fn.4), %o0
	mov	0, %o1
	mov	0, %o2
	call	GOMP_parallel_start, 0
	 nop
	mov	0, %o0
	call	nesting_and_tasks.omp_fn.4, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %g2
	ld	[%fp-4], %g1
	cmp	%g2, %g1
	bne	.LL572
	 nop
	b	.LL578
	 nop
.LL576:
	ld	[%fp+68], %g1
	ld	[%g1], %g1
	mov	%g1, %o0
	call	fibonacci, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %g2
	ld	[%fp+68], %g1
	ld	[%g1], %g1
	sethi	%hi(answers.3373), %g3
	or	%g3, %lo(answers.3373), %g3
	sll	%g1, 2, %g1
	ld	[%g3+%g1], %g1
	cmp	%g2, %g1
	be	.LL577
	 nop
.LL574:
	sethi	%hi(all_right), %g1
	or	%g1, %lo(all_right), %g1
	st	%g0, [%g1+20]
	b	.LL577
	 nop
.LL572:
	sethi	%hi(all_right), %g1
	or	%g1, %lo(all_right), %g1
	st	%g0, [%g1+20]
	b	.LL576
	 nop
.LL578:
	call	omp_get_level, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 1
	bne	.LL572
	 nop
	b	.LL576
	 nop
.LL577:
	restore
	jmp	%o7+8
	 nop
	.size	nesting_and_tasks.omp_fn.3, .-nesting_and_tasks.omp_fn.3
	.align 4
	.type	nesting_and_tasks.omp_fn.4, #function
	.proc	020
nesting_and_tasks.omp_fn.4:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	call	omp_get_level, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 2
	bne	.LL580
	 nop
	b	.LL584
	 nop
.LL582:
	restore
	jmp	%o7+8
	 nop
.LL580:
	sethi	%hi(all_right), %g1
	or	%g1, %lo(all_right), %g1
	st	%g0, [%g1+20]
	b	.LL582
	 nop
.LL584:
	call	omp_get_num_threads, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 1
	bne	.LL580
	 nop
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL580
	 nop
	b	.LL582
	 nop
	.size	nesting_and_tasks.omp_fn.4, .-nesting_and_tasks.omp_fn.4
	.section	".rodata"
	.align 4
	.type	answers.3373, #object
	.size	answers.3373, 32
answers.3373:
	.long	0
	.long	1
	.long	1
	.long	2
	.long	3
	.long	5
	.long	8
	.long	13
	.section	".text"
	.align 4
	.type	fibonacci.omp_fn.5, #function
	.proc	020
fibonacci.omp_fn.5:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	ld	[%g1+4], %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	add	%g1, -1, %g1
	mov	%g1, %o0
	call	fibonacci, 0
	 nop
	mov	%o0, %g2
	ld	[%fp+68], %g1
	ld	[%g1], %g1
	st	%g2, [%g1]
	restore
	jmp	%o7+8
	 nop
	.size	fibonacci.omp_fn.5, .-fibonacci.omp_fn.5
	.align 4
	.type	fibonacci.omp_fn.6, #function
	.proc	020
fibonacci.omp_fn.6:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	ld	[%g1+4], %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	add	%g1, -2, %g1
	mov	%g1, %o0
	call	fibonacci, 0
	 nop
	mov	%o0, %g2
	ld	[%fp+68], %g1
	ld	[%g1], %g1
	st	%g2, [%g1]
	restore
	jmp	%o7+8
	 nop
	.size	fibonacci.omp_fn.6, .-fibonacci.omp_fn.6
	.align 4
	.type	barriers.omp_fn.7, #function
	.proc	020
barriers.omp_fn.7:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	ld	[%g1], %g1
	and	%g1, 255, %g1
	sll	%g1, 12, %l0
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %g1
	add	%l0, %g1, %g2
	sethi	%tle_hix22(kept), %g1
	xor	%g1, %tle_lox10(kept), %g1
	st	%g2, [%g7+%g1]
	mov	1, %g1
	st	%g1, [%fp-12]
.LL595:
	ld	[%fp+68], %g1
	ld	[%g1+8], %g1
	ld	[%fp-12], %g2
	cmp	%g2, %g1
	bg	.LL600
	 nop
.LL590:
	ld	[%fp-12], %g1
	ld	[%fp+68], %g2
	ld	[%g2], %g2
	mov	%g2, %o0
	mov	%g1, %o1
	call	delay, 0
	 nop
	ld	[%fp+68], %g1
	ld	[%g1+12], %l0
	call	GOMP_atomic_start, 0
	 nop
	ld	[%l0], %g1
	add	%g1, 1, %g1
	st	%g1, [%l0]
	call	GOMP_atomic_end, 0
	 nop
	call	GOMP_barrier, 0
	 nop
	stbar
	ld	[%fp+68], %g1
	ld	[%g1+4], %g2
	ld	[%fp-12], %g1
	smul	%g2, %g1, %g2
	ld	[%fp+68], %g1
	ld	[%g1+12], %g1
	ld	[%g1], %g1
	cmp	%g2, %g1
	bg	.LL591
	 nop
.LL598:
	call	GOMP_barrier, 0
	 nop
	call	GOMP_single_copy_start, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	be	.LL592
	 nop
	b	.LL601
	 nop
.LL597:
	call	GOMP_barrier, 0
	 nop
	ld	[%fp-12], %g1
	add	%g1, 85, %g2
	ld	[%fp-8], %g1
	cmp	%g2, %g1
	bne	.LL594
	 nop
.LL596:
	ld	[%fp-12], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-12]
	b	.LL595
	 nop
.LL594:
	sethi	%hi(all_right), %g1
	or	%g1, %lo(all_right), %g1
	st	%g0, [%g1+16]
	b	.LL596
	 nop
.LL601:
	ld	[%g1], %g1
	st	%g1, [%fp-8]
	b	.LL597
	 nop
.LL592:
	ld	[%fp-12], %g1
	add	%g1, 85, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	st	%g1, [%fp-4]
	add	%fp, -4, %g1
	mov	%g1, %o0
	call	GOMP_single_copy_end, 0
	 nop
	b	.LL597
	 nop
.LL591:
	sethi	%hi(all_right), %g1
	or	%g1, %lo(all_right), %g1
	st	%g0, [%g1+16]
	b	.LL598
	 nop
.LL600:
	restore
	jmp	%o7+8
	 nop
	.size	barriers.omp_fn.7, .-barriers.omp_fn.7
	.align 4
	.type	barriers.omp_fn.8, #function
	.proc	020
barriers.omp_fn.8:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	ld	[%g1], %g1
	and	%g1, 255, %g1
	sll	%g1, 12, %l0
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %g1
	add	%l0, %g1, %g2
	sethi	%tle_hix22(kept), %g1
	xor	%g1, %tle_lox10(kept), %g1
	ld	[%g7+%g1], %g1
	cmp	%g2, %g1
	be	.LL605
	 nop
.LL603:
	sethi	%hi(all_right), %g1
	or	%g1, %lo(all_right), %g1
	st	%g0, [%g1+16]
.LL605:
	restore
	jmp	%o7+8
	 nop
	.size	barriers.omp_fn.8, .-barriers.omp_fn.8
	.common	.gomp_critical_user_soak_named,4,4
	.align 4
	.type	counters.omp_fn.9, #function
	.proc	020
counters.omp_fn.9:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%g0, [%fp-4]
.LL608:
	ld	[%fp+68], %g1
	ld	[%g1+4], %g1
	ld	[%fp-4], %g2
	cmp	%g2, %g1
	bge	.LL610
	 nop
.LL607:
	ld	[%fp-4], %g1
	ld	[%fp+68], %g2
	ld	[%g2], %g2
	mov	%g2, %o0
	mov	%g1, %o1
	call	delay, 0
	 nop
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp+68], %g1
	ld	[%g1+8], %g1
	add	%g1, 1, %g2
	ld	[%fp+68], %g1
	st	%g2, [%g1+8]
	call	GOMP_critical_end, 0
	 nop
	sethi	%hi(.gomp_critical_user_soak_named), %g1
	or	%g1, %lo(.gomp_critical_user_soak_named), %o0
	call	GOMP_critical_name_start, 0
	 nop
	ld	[%fp+68], %g1
	ld	[%g1+12], %g1
	add	%g1, 1, %g2
	ld	[%fp+68], %g1
	st	%g2, [%g1+12]
	sethi	%hi(.gomp_critical_user_soak_named), %g1
	or	%g1, %lo(.gomp_critical_user_soak_named), %o0
	call	GOMP_critical_name_end, 0
	 nop
	ld	[%fp+68], %g1
	ld	[%g1+16], %l0
	call	GOMP_atomic_start, 0
	 nop
	ld	[%l0], %g1
	add	%g1, 1, %g1
	st	%g1, [%l0]
	call	GOMP_atomic_end, 0
	 nop
	sethi	%hi(lock), %g1
	or	%g1, %lo(lock), %o0
	call	omp_set_lock, 0
	 nop
	ld	[%fp+68], %g1
	ld	[%g1+20], %g1
	add	%g1, 1, %g2
	ld	[%fp+68], %g1
	st	%g2, [%g1+20]
	sethi	%hi(lock), %g1
	or	%g1, %lo(lock), %o0
	call	omp_unset_lock, 0
	 nop
	sethi	%hi(nest_lock), %g1
	or	%g1, %lo(nest_lock), %o0
	call	omp_set_nest_lock, 0
	 nop
	sethi	%hi(nest_lock), %g1
	or	%g1, %lo(nest_lock), %o0
	call	omp_set_nest_lock, 0
	 nop
	ld	[%fp+68], %g1
	ld	[%g1+24], %g1
	add	%g1, 1, %g2
	ld	[%fp+68], %g1
	st	%g2, [%g1+24]
	sethi	%hi(nest_lock), %g1
	or	%g1, %lo(nest_lock), %o0
	call	omp_unset_nest_lock, 0
	 nop
	sethi	%hi(nest_lock), %g1
	or	%g1, %lo(nest_lock), %o0
	call	omp_unset_nest_lock, 0
	 nop
	ld	[%fp-4], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-4]
	b	.LL608
	 nop
.LL610:
	restore
	jmp	%o7+8
	 nop
	.size	counters.omp_fn.9, .-counters.omp_fn.9
	.align 4
	.type	chain_of_work_shares.omp_fn.10, #function
	.proc	020
chain_of_work_shares.omp_fn.10:
	save	%sp, -120, %sp
	st	%i0, [%fp+68]
	st	%g0, [%fp-20]
.LL615:
	ld	[%fp+68], %g1
	ld	[%g1+4], %g1
	ld	[%fp-20], %g2
	cmp	%g2, %g1
	bge	.LL630
	 nop
.LL612:
	ld	[%fp-20], %g1
	ld	[%fp+68], %g2
	ld	[%g2], %g2
	mov	%g2, %o0
	mov	%g1, %o1
	call	delay, 0
	 nop
	ld	[%fp-20], %g2
	sra	%g2, 31, %g1
	wr	%g1, 0, %y
	nop
	nop
	nop
	sdiv	%g2, 3, %g3
	mov	%g3, %g1
	add	%g1, %g1, %g1
	add	%g1, %g3, %g1
	sub	%g2, %g1, %g1
	cmp	%g1, 0
	be	.LL613
	 nop
	b	.LL631
	 nop
.LL621:
	ld	[%fp-20], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-20]
	b	.LL615
	 nop
.LL631:
	ld	[%fp-20], %g2
	sra	%g2, 31, %g1
	wr	%g1, 0, %y
	nop
	nop
	nop
	sdiv	%g2, 3, %g3
	mov	%g3, %g1
	add	%g1, %g1, %g1
	add	%g1, %g3, %g1
	sub	%g2, %g1, %g1
	cmp	%g1, 1
	be	.LL616
	 nop
	mov	2, %o0
	call	GOMP_sections_start, 0
	 nop
	mov	%o0, %g1
.LL622:
	cmp	%g1, 1
	be	.LL619
	 nop
	cmp	%g1, 1
	blu	.LL618
	 nop
	cmp	%g1, 2
	be	.LL620
	 nop
	ta	5
.LL618:
	call	GOMP_sections_end_nowait, 0
	 nop
	b	.LL621
	 nop
.LL623:
	call	GOMP_sections_next, 0
	 nop
	mov	%o0, %g1
	b	.LL622
	 nop
.LL620:
	ld	[%fp+68], %g1
	ld	[%g1+20], %l0
	call	GOMP_atomic_start, 0
	 nop
	ld	[%l0], %g1
	add	%g1, 1, %g1
	st	%g1, [%l0]
	call	GOMP_atomic_end, 0
	 nop
	b	.LL623
	 nop
.LL619:
	ld	[%fp+68], %g1
	ld	[%g1+20], %l0
	call	GOMP_atomic_start, 0
	 nop
	ld	[%l0], %g1
	add	%g1, 1, %g1
	st	%g1, [%l0]
	call	GOMP_atomic_end, 0
	 nop
	b	.LL623
	 nop
.LL616:
	ld	[%fp+68], %g1
	ld	[%g1+8], %g3
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	0, %o0
	mov	%g3, %o1
	mov	1, %o2
	mov	%g2, %o3
	mov	%g1, %o4
	call	GOMP_loop_runtime_start, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL624
	 nop
.LL626:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l1
.LL625:
	ld	[%fp+68], %g1
	ld	[%g1+16], %l0
	call	GOMP_atomic_start, 0
	 nop
	ld	[%l0], %g1
	add	%g1, 1, %g1
	st	%g1, [%l0]
	call	GOMP_atomic_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l1
	bl	.LL625
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_runtime_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL626
	 nop
.LL624:
	call	GOMP_loop_end_nowait, 0
	 nop
	b	.LL621
	 nop
.LL613:
	call	GOMP_single_start, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 1
	bne	.LL621
	 nop
.LL627:
	ld	[%fp+68], %g1
	ld	[%g1+12], %l0
	call	GOMP_atomic_start, 0
	 nop
	ld	[%l0], %g1
	add	%g1, 1, %g1
	st	%g1, [%l0]
	call	GOMP_atomic_end, 0
	 nop
	b	.LL621
	 nop
.LL630:
	restore
	jmp	%o7+8
	 nop
	.size	chain_of_work_shares.omp_fn.10, .-chain_of_work_shares.omp_fn.10
	.align 4
	.type	ordered_loop.omp_fn.11, #function
	.proc	020
ordered_loop.omp_fn.11:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	ld	[%g1+4], %g3
	add	%fp, -12, %g2
	add	%fp, -8, %g1
	mov	0, %o0
	mov	%g3, %o1
	mov	1, %o2
	mov	%g2, %o3
	mov	%g1, %o4
	call	GOMP_loop_ordered_runtime_start, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL633
	 nop
.LL636:
	ld	[%fp-12], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %l0
.LL635:
	ld	[%fp-4], %g1
	ld	[%fp+68], %g2
	ld	[%g2], %g2
	mov	%g2, %o0
	mov	%g1, %o1
	call	delay, 0
	 nop
	ld	[%fp+68], %g1
	ld	[%g1+8], %g2
	ld	[%fp-4], %g1
	sra	%g1, 31, %g4
	wr	%g4, 0, %y
	nop
	nop
	nop
	sdiv	%g1, %g2, %g3
	smul	%g3, %g2, %g2
	sub	%g1, %g2, %g1
	cmp	%g1, 0
	bne	.LL634
	 nop
.LL637:
	ld	[%fp-4], %g1
	add	%g1, 1, %g1
	ld	[%fp+68], %g2
	ld	[%g2], %g2
	mov	%g2, %o0
	mov	%g1, %o1
	call	delay, 0
	 nop
	ld	[%fp-4], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	cmp	%g1, %l0
	bl	.LL635
	 nop
	add	%fp, -12, %g2
	add	%fp, -8, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_ordered_runtime_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL636
	 nop
	b	.LL633
	 nop
.LL634:
	call	GOMP_ordered_start, 0
	 nop
	sethi	%hi(filled), %g1
	or	%g1, %lo(filled), %g1
	ld	[%g1], %g1
	sethi	%hi(sequence), %g2
	or	%g2, %lo(sequence), %g3
	sll	%g1, 2, %g2
	ld	[%fp-4], %g4
	st	%g4, [%g3+%g2]
	add	%g1, 1, %g2
	sethi	%hi(filled), %g1
	or	%g1, %lo(filled), %g1
	st	%g2, [%g1]
	call	GOMP_ordered_end, 0
	 nop
	b	.LL637
	 nop
.LL633:
	call	GOMP_loop_end_nowait, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	ordered_loop.omp_fn.11, .-ordered_loop.omp_fn.11
	.align 4
	.type	loops.omp_fn.12, #function
	.proc	020
loops.omp_fn.12:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	st	%g0, [%fp-16]
	ld	[%fp+68], %g1
	ld	[%g1+4], %g1
	add	%g1, -1, %g1
	mov	%g1, %g3
	add	%fp, -12, %g2
	add	%fp, -8, %g1
	mov	%g3, %o0
	mov	-1, %o1
	mov	-1, %o2
	mov	%g2, %o3
	mov	%g1, %o4
	call	GOMP_loop_runtime_start, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL640
	 nop
.LL642:
	ld	[%fp-12], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %l1
.LL641:
	ld	[%fp-4], %g1
	ld	[%fp+68], %g2
	ld	[%g2], %g2
	mov	%g2, %o0
	mov	%g1, %o1
	call	delay, 0
	 nop
	ld	[%fp-4], %g1
	mov	%g1, %g2
	add	%g2, %g2, %g2
	add	%g2, %g1, %g1
	ld	[%fp-16], %g2
	add	%g2, %g1, %g1
	st	%g1, [%fp-16]
	ld	[%fp-4], %g1
	sll	%g1, 2, %g2
	sethi	%hi(hits), %g1
	or	%g1, %lo(hits), %g1
	add	%g2, %g1, %l0
	call	GOMP_atomic_start, 0
	 nop
	ld	[%l0], %g1
	add	%g1, 1, %g1
	st	%g1, [%l0]
	call	GOMP_atomic_end, 0
	 nop
	ld	[%fp-4], %g1
	add	%g1, -1, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	cmp	%g1, %l1
	bg	.LL641
	 nop
	add	%fp, -12, %g2
	add	%fp, -8, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_runtime_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL642
	 nop
.LL640:
	call	GOMP_loop_end_nowait, 0
	 nop
	ld	[%fp+68], %g1
	add	%g1, 8, %l0
	call	GOMP_atomic_start, 0
	 nop
	ld	[%l0], %g2
	ld	[%fp-16], %g1
	add	%g2, %g1, %g1
	st	%g1, [%l0]
	call	GOMP_atomic_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	loops.omp_fn.12, .-loops.omp_fn.12
	.align 4
	.type	loops.omp_fn.13, #function
	.proc	020
loops.omp_fn.13:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	st	%g0, [%fp-16]
	ld	[%fp+68], %g1
	ld	[%g1+4], %g3
	add	%fp, -12, %g2
	add	%fp, -8, %g1
	mov	0, %o0
	mov	%g3, %o1
	mov	1, %o2
	mov	%g2, %o3
	mov	%g1, %o4
	call	GOMP_loop_runtime_start, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL645
	 nop
.LL647:
	ld	[%fp-12], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %l1
.LL646:
	ld	[%fp-4], %g1
	ld	[%fp+68], %g2
	ld	[%g2], %g2
	mov	%g2, %o0
	mov	%g1, %o1
	call	delay, 0
	 nop
	ld	[%fp-4], %g1
	mov	%g1, %g2
	add	%g2, %g2, %g2
	add	%g2, %g1, %g1
	ld	[%fp-16], %g2
	add	%g2, %g1, %g1
	st	%g1, [%fp-16]
	ld	[%fp-4], %g1
	sll	%g1, 2, %g2
	sethi	%hi(hits), %g1
	or	%g1, %lo(hits), %g1
	add	%g2, %g1, %l0
	call	GOMP_atomic_start, 0
	 nop
	ld	[%l0], %g1
	add	%g1, 1, %g1
	st	%g1, [%l0]
	call	GOMP_atomic_end, 0
	 nop
	ld	[%fp-4], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	cmp	%g1, %l1
	bl	.LL646
	 nop
	add	%fp, -12, %g2
	add	%fp, -8, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_runtime_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL647
	 nop
.LL645:
	call	GOMP_loop_end_nowait, 0
	 nop
	ld	[%fp+68], %g1
	add	%g1, 8, %l0
	call	GOMP_atomic_start, 0
	 nop
	ld	[%l0], %g2
	ld	[%fp-16], %g1
	add	%g2, %g1, %g1
	st	%g1, [%l0]
	call	GOMP_atomic_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	loops.omp_fn.13, .-loops.omp_fn.13
	.section	".rodata"
	.align 4
	.type	kinds.3140, #object
	.size	kinds.3140, 12
kinds.3140:
	.long	1
	.long	2
	.long	3
	.section	".text"
	.align 4
	.type	start_mmu_on_every_core.omp_fn.14, #function
	.proc	020
start_mmu_on_every_core.omp_fn.14:
	save	%sp, -136, %sp
	st	%i0, [%fp+68]
	sethi	%hi(context_table), %g1
	or	%g1, %lo(context_table), %g1
	st	%g1, [%fp-40]
	ld	[%fp-40], %g1
	st	%g1, [%fp-36]
	ld	[%fp-36], %g1
	srl	%g1, 6, %g1
	sll	%g1, 2, %g1
	or	%g1, 1, %g1
	st	%g1, [%fp-28]
	mov	256, %g1
	st	%g1, [%fp-32]
	ld	[%fp-28], %g1
	ld	[%fp-32], %g2
! 96 "validation/multicore/soak/openmp_mix_mmu_on/../openmp_mix/../../openmp_mmu/../../sparc_core/c/mmu/mmu_common.h" 1
	sta %g1, [%g2] 0x04
! 0 "" 2
	ld	[%fp+68], %g1
	ld	[%g1], %g1
	cmp	%g1, 0
	bne	.LL650
	 nop
	b	.LL658
	 nop
.LL656:
	st	%g1, [%fp-20]
	mov	512, %g1
	st	%g1, [%fp-24]
	ld	[%fp-20], %g1
	ld	[%fp-24], %g2
! 96 "validation/multicore/soak/openmp_mix_mmu_on/../openmp_mix/../../openmp_mmu/../../sparc_core/c/mmu/mmu_common.h" 1
	sta %g1, [%g2] 0x04
! 0 "" 2
	mov	1, %g1
	st	%g1, [%fp-12]
	st	%g0, [%fp-16]
	ld	[%fp-12], %g1
	ld	[%fp-16], %g2
! 96 "validation/multicore/soak/openmp_mix_mmu_on/../openmp_mix/../../openmp_mmu/../../sparc_core/c/mmu/mmu_common.h" 1
	sta %g1, [%g2] 0x04
! 0 "" 2
	st	%g0, [%fp-8]
	ld	[%fp-8], %g1
! 90 "validation/multicore/soak/openmp_mix_mmu_on/../openmp_mix/../../openmp_mmu/../../sparc_core/c/mmu/mmu_common.h" 1
	lda [%g1] 0x04, %g1
! 0 "" 2
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	and	%g1, 1, %g1
	cmp	%g1, 0
	be	.LL652
	 nop
.LL655:
	ld	[%fp+68], %g1
	ld	[%g1+4], %g1
	cmp	%g1, 0
	be	.LL657
	 nop
.LL653:
	call	tlb_shootdown_start_on_this_core, 0
	 nop
	b	.LL657
	 nop
.LL652:
	ld	[%fp+68], %g1
	st	%g0, [%g1+8]
	b	.LL655
	 nop
.LL658:
	mov	0, %g1
	b	.LL656
	 nop
.LL650:
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %g1
	sll	%g1, 2, %g1
	ld	[%fp+68], %g2
	ld	[%g2], %g2
	add	%g2, %g1, %g1
	ld	[%g1], %g1
	b	.LL656
	 nop
.LL657:
	restore
	jmp	%o7+8
	 nop
	.size	start_mmu_on_every_core.omp_fn.14, .-start_mmu_on_every_core.omp_fn.14
	.ident	"GCC: (GNU) 4.4.3"
