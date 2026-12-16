	.file	"openmp_mix.c"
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
	.type	report, #function
	.proc	020
report:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+72], %g1
	cmp	%g1, 31
	bgu	.LL368
	 nop
	ld	[%fp+72], %g1
	mov	1, %g2
	sll	%g2, %g1, %g1
	add	%g1, -1, %g1
	b	.LL369
	 nop
.LL368:
	mov	-1, %g1
.LL369:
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
	b	.LL376
	 nop
.LL377:
	ld	[%fp-8], %g1
	add	%g1, -1, %g1
	st	%g1, [%fp-8]
.LL376:
	ld	[%fp-8], %g1
	cmp	%g1, 0
	bne	.LL377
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
	sethi	%hi(kinds.2595), %g2
	or	%g2, %lo(kinds.2595), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	cmp	%g1, 1
	bne	.LL380
	 nop
	mov	2, %o0
	call	random_below, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL381
	 nop
.LL380:
	mov	9, %o0
	call	random_below, 0
	 nop
	mov	%o0, %g1
	add	%g1, 1, %g1
	b	.LL382
	 nop
.LL381:
	mov	0, %g1
.LL382:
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
	b	.LL385
	 nop
.LL386:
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
.LL385:
	ld	[%fp-36], %g2
	ld	[%fp-44], %g1
	cmp	%g2, %g1
	bl	.LL386
	 nop
	ld	[%fp-40], %g1
	cmp	%g1, 0
	be	.LL387
	 nop
	ld	[%fp-32], %g1
	st	%g1, [%fp-60]
	ld	[%fp+68], %g1
	st	%g1, [%fp-68]
	ld	[%fp-44], %g1
	st	%g1, [%fp-64]
	ld	[%fp+72], %g1
	add	%fp, -68, %g2
	sethi	%hi(loops.omp_fn.11), %g3
	or	%g3, %lo(loops.omp_fn.11), %o0
	mov	%g2, %o1
	mov	%g1, %o2
	call	GOMP_parallel_start, 0
	 nop
	add	%fp, -68, %g1
	mov	%g1, %o0
	call	loops.omp_fn.11, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	ld	[%fp-60], %g1
	st	%g1, [%fp-32]
	ld	[%fp-68], %g1
	st	%g1, [%fp+68]
	ld	[%fp-64], %g1
	st	%g1, [%fp-44]
	b	.LL388
	 nop
.LL387:
	ld	[%fp-32], %g1
	st	%g1, [%fp-48]
	ld	[%fp+68], %g1
	st	%g1, [%fp-56]
	ld	[%fp-44], %g1
	st	%g1, [%fp-52]
	ld	[%fp+72], %g1
	add	%fp, -56, %g2
	sethi	%hi(loops.omp_fn.12), %g3
	or	%g3, %lo(loops.omp_fn.12), %o0
	mov	%g2, %o1
	mov	%g1, %o2
	call	GOMP_parallel_start, 0
	 nop
	add	%fp, -56, %g1
	mov	%g1, %o0
	call	loops.omp_fn.12, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	ld	[%fp-48], %g1
	st	%g1, [%fp-32]
	ld	[%fp-56], %g1
	st	%g1, [%fp+68]
	ld	[%fp-52], %g1
	st	%g1, [%fp-44]
.LL388:
	ld	[%fp-32], %g2
	ld	[%fp-28], %g1
	cmp	%g2, %g1
	be	.LL389
	 nop
	sethi	%hi(all_right), %g1
	or	%g1, %lo(all_right), %g1
	st	%g0, [%g1]
.LL389:
	st	%g0, [%fp-36]
	b	.LL390
	 nop
.LL392:
	ld	[%fp-36], %g1
	sethi	%hi(hits), %g2
	or	%g2, %lo(hits), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	cmp	%g1, 1
	be	.LL391
	 nop
	sethi	%hi(all_right), %g1
	or	%g1, %lo(all_right), %g1
	st	%g0, [%g1]
.LL391:
	ld	[%fp-36], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-36]
.LL390:
	ld	[%fp-36], %g2
	ld	[%fp-44], %g1
	cmp	%g2, %g1
	bl	.LL392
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
	sethi	%hi(ordered_loop.omp_fn.10), %g3
	or	%g3, %lo(ordered_loop.omp_fn.10), %o0
	mov	%g2, %o1
	mov	%g1, %o2
	call	GOMP_parallel_start, 0
	 nop
	add	%fp, -40, %g1
	mov	%g1, %o0
	call	ordered_loop.omp_fn.10, 0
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
	b	.LL395
	 nop
.LL397:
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
	be	.LL396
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
	be	.LL396
	 nop
	sethi	%hi(all_right), %g1
	or	%g1, %lo(all_right), %g1
	st	%g0, [%g1+4]
.LL396:
	ld	[%fp-20], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-20]
.LL395:
	ld	[%fp-20], %g2
	ld	[%fp-28], %g1
	cmp	%g2, %g1
	bl	.LL397
	 nop
	sethi	%hi(filled), %g1
	or	%g1, %lo(filled), %g1
	ld	[%g1], %g2
	ld	[%fp-16], %g1
	cmp	%g2, %g1
	be	.LL399
	 nop
	sethi	%hi(all_right), %g1
	or	%g1, %lo(all_right), %g1
	st	%g0, [%g1+4]
.LL399:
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
	sethi	%hi(chain_of_work_shares.omp_fn.9), %g3
	or	%g3, %lo(chain_of_work_shares.omp_fn.9), %o0
	mov	%g2, %o1
	mov	%g1, %o2
	call	GOMP_parallel_start, 0
	 nop
	add	%fp, -52, %g1
	mov	%g1, %o0
	call	chain_of_work_shares.omp_fn.9, 0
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
	bne	.LL401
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
	bne	.LL401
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
	be	.LL403
	 nop
.LL401:
	sethi	%hi(all_right), %g1
	or	%g1, %lo(all_right), %g1
	st	%g0, [%g1+8]
.LL403:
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
	sethi	%hi(counters.omp_fn.8), %g3
	or	%g3, %lo(counters.omp_fn.8), %o0
	mov	%g2, %o1
	mov	%g1, %o2
	call	GOMP_parallel_start, 0
	 nop
	add	%fp, -36, %g1
	mov	%g1, %o0
	call	counters.omp_fn.8, 0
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
	bne	.LL405
	 nop
	ld	[%fp+72], %g2
	ld	[%fp-8], %g1
	smul	%g2, %g1, %g2
	ld	[%fp-44], %g1
	cmp	%g2, %g1
	bne	.LL405
	 nop
	ld	[%fp+72], %g2
	ld	[%fp-8], %g1
	smul	%g2, %g1, %g2
	ld	[%fp-48], %g1
	cmp	%g2, %g1
	bne	.LL405
	 nop
	ld	[%fp+72], %g2
	ld	[%fp-8], %g1
	smul	%g2, %g1, %g2
	ld	[%fp-52], %g1
	cmp	%g2, %g1
	bne	.LL405
	 nop
	ld	[%fp+72], %g2
	ld	[%fp-8], %g1
	smul	%g2, %g1, %g2
	ld	[%fp-56], %g1
	cmp	%g2, %g1
	be	.LL407
	 nop
.LL405:
	sethi	%hi(all_right), %g1
	or	%g1, %lo(all_right), %g1
	st	%g0, [%g1+12]
.LL407:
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
	sethi	%hi(barriers.omp_fn.6), %g3
	or	%g3, %lo(barriers.omp_fn.6), %o0
	mov	%g2, %o1
	mov	%g1, %o2
	call	GOMP_parallel_start, 0
	 nop
	add	%fp, -36, %g1
	mov	%g1, %o0
	call	barriers.omp_fn.6, 0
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
	sethi	%hi(barriers.omp_fn.7), %g3
	or	%g3, %lo(barriers.omp_fn.7), %o0
	mov	%g2, %o1
	mov	%g1, %o2
	call	GOMP_parallel_start, 0
	 nop
	add	%fp, -20, %g1
	mov	%g1, %o0
	call	barriers.omp_fn.7, 0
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
	bg	.LL411
	 nop
	ld	[%fp+68], %g1
	b	.LL412
	 nop
.LL411:
	ld	[%fp+68], %g1
	st	%g1, [%fp-12]
	add	%fp, -20, %g1
	st	%g1, [%fp-16]
	add	%fp, -16, %g1
	st	%g0, [%sp+92]
	sethi	%hi(fibonacci.omp_fn.4), %g2
	or	%g2, %lo(fibonacci.omp_fn.4), %o0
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
	sethi	%hi(fibonacci.omp_fn.5), %g2
	or	%g2, %lo(fibonacci.omp_fn.5), %o0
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
.LL412:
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
	sethi	%hi(nesting_and_tasks.omp_fn.2), %g3
	or	%g3, %lo(nesting_and_tasks.omp_fn.2), %o0
	mov	%g2, %o1
	mov	%g1, %o2
	call	GOMP_parallel_start, 0
	 nop
	add	%fp, -12, %g1
	mov	%g1, %o0
	call	nesting_and_tasks.omp_fn.2, 0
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
	b	.LL417
	 nop
.LL418:
	ld	[%fp-16], %g1
	sethi	%hi(stage_values), %g2
	or	%g2, %lo(stage_values), %g2
	sll	%g1, 2, %g1
	ld	[%fp-16], %g3
	st	%g3, [%g2+%g1]
	ld	[%fp-16], %g1
	sethi	%hi(expected.2857), %g2
	or	%g2, %lo(expected.2857), %g2
	sll	%g1, 2, %g1
	ld	[%fp-16], %g3
	st	%g3, [%g2+%g1]
	ld	[%fp-16], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-16]
.LL417:
	ld	[%fp-16], %g2
	ld	[%fp-24], %g1
	cmp	%g2, %g1
	bl	.LL418
	 nop
	st	%g0, [%fp-20]
	b	.LL419
	 nop
.LL422:
	ld	[%fp+68], %g1
	st	%g1, [%fp-36]
	ld	[%fp-24], %g1
	st	%g1, [%fp-32]
	ld	[%fp-20], %g1
	st	%g1, [%fp-28]
	ld	[%fp+72], %g1
	add	%fp, -36, %g2
	sethi	%hi(loops_in_a_row.omp_fn.1), %g3
	or	%g3, %lo(loops_in_a_row.omp_fn.1), %o0
	mov	%g2, %o1
	mov	%g1, %o2
	call	GOMP_parallel_start, 0
	 nop
	add	%fp, -36, %g1
	mov	%g1, %o0
	call	loops_in_a_row.omp_fn.1, 0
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
	b	.LL420
	 nop
.LL421:
	ld	[%fp-16], %g4
	ld	[%fp-16], %g1
	sethi	%hi(expected.2857), %g2
	or	%g2, %lo(expected.2857), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	mov	%g1, %g2
	add	%g2, %g2, %g2
	add	%g2, %g1, %g2
	ld	[%fp-20], %g1
	add	%g2, %g1, %g3
	sethi	%hi(expected.2857), %g1
	or	%g1, %lo(expected.2857), %g2
	sll	%g4, 2, %g1
	st	%g3, [%g2+%g1]
	ld	[%fp-16], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-16]
.LL420:
	ld	[%fp-16], %g2
	ld	[%fp-24], %g1
	cmp	%g2, %g1
	bl	.LL421
	 nop
	ld	[%fp-20], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-20]
.LL419:
	ld	[%fp-20], %g1
	cmp	%g1, 4
	ble	.LL422
	 nop
	st	%g0, [%fp-16]
	b	.LL423
	 nop
.LL425:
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
	sethi	%hi(expected.2857), %g3
	or	%g3, %lo(expected.2857), %g3
	sll	%g1, 2, %g1
	ld	[%g3+%g1], %g1
	cmp	%g2, %g1
	be	.LL424
	 nop
	sethi	%hi(all_right), %g1
	or	%g1, %lo(all_right), %g1
	st	%g0, [%g1+24]
.LL424:
	ld	[%fp-16], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-16]
.LL423:
	ld	[%fp-16], %g2
	ld	[%fp-24], %g1
	cmp	%g2, %g1
	bl	.LL425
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
	sethi	%hi(test_locks.omp_fn.0), %g3
	or	%g3, %lo(test_locks.omp_fn.0), %o0
	mov	%g2, %o1
	mov	%g1, %o2
	call	GOMP_parallel_start, 0
	 nop
	add	%fp, -24, %g1
	mov	%g1, %o0
	call	test_locks.omp_fn.0, 0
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
	be	.LL429
	 nop
	sethi	%hi(all_right), %g1
	or	%g1, %lo(all_right), %g1
	st	%g0, [%g1+28]
.LL429:
	restore
	jmp	%o7+8
	 nop
	.size	test_locks, .-test_locks
	.align 4
	.global omp_program_main
	.type	omp_program_main, #function
	.proc	04
omp_program_main:
	save	%sp, -120, %sp
	st	%g0, [%fp-20]
	call	omp_get_num_procs, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-8]
	st	%g0, [%fp-12]
	b	.LL431
	 nop
.LL432:
	ld	[%fp-12], %g1
	sethi	%hi(all_right), %g2
	or	%g2, %lo(all_right), %g2
	sll	%g1, 2, %g1
	mov	1, %g3
	st	%g3, [%g2+%g1]
	ld	[%fp-12], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-12]
.LL431:
	ld	[%fp-12], %g1
	cmp	%g1, 7
	ble	.LL432
	 nop
	sethi	%hi(lock), %g1
	or	%g1, %lo(lock), %o0
	call	omp_init_lock, 0
	 nop
	sethi	%hi(nest_lock), %g1
	or	%g1, %lo(nest_lock), %o0
	call	omp_init_nest_lock, 0
	 nop
	st	%g0, [%fp-16]
	b	.LL433
	 nop
.LL444:
	ld	[%fp-8], %g1
	mov	%g1, %o0
	call	random_below, 0
	 nop
	mov	%o0, %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-4]
	ld	[%fp-16], %g1
	and	%g1, 7, %g1
	cmp	%g1, 6
	bgu	.LL434
	 nop
	sll	%g1, 2, %g2
	sethi	%hi(.LL442), %g1
	or	%g1, %lo(.LL442), %g1
	ld	[%g2+%g1], %g1
	jmp	%g1
	 nop
	.section	".rodata"
	.section	".text"
.LL435:
	ld	[%fp-16], %o0
	ld	[%fp-4], %o1
	call	loops, 0
	 nop
	b	.LL443
	 nop
.LL436:
	ld	[%fp-16], %o0
	ld	[%fp-4], %o1
	call	ordered_loop, 0
	 nop
	b	.LL443
	 nop
.LL437:
	ld	[%fp-16], %o0
	ld	[%fp-4], %o1
	call	chain_of_work_shares, 0
	 nop
	b	.LL443
	 nop
.LL438:
	ld	[%fp-16], %o0
	ld	[%fp-4], %o1
	call	counters, 0
	 nop
	b	.LL443
	 nop
.LL439:
	ld	[%fp-16], %o0
	ld	[%fp-4], %o1
	call	barriers, 0
	 nop
	b	.LL443
	 nop
.LL440:
	ld	[%fp-16], %o0
	ld	[%fp-4], %o1
	call	nesting_and_tasks, 0
	 nop
	b	.LL443
	 nop
.LL441:
	ld	[%fp-16], %o0
	ld	[%fp-4], %o1
	call	loops_in_a_row, 0
	 nop
	b	.LL443
	 nop
.LL434:
	ld	[%fp-16], %o0
	ld	[%fp-4], %o1
	call	test_locks, 0
	 nop
.LL443:
	ld	[%fp-16], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-16]
.LL433:
	ld	[%fp-16], %g1
	cmp	%g1, 15
	bleu	.LL444
	 nop
	st	%g0, [%fp-12]
	b	.LL445
	 nop
.LL447:
	ld	[%fp-12], %g1
	sethi	%hi(all_right), %g2
	or	%g2, %lo(all_right), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	cmp	%g1, 0
	be	.LL446
	 nop
	mov	1, %g2
	ld	[%fp-12], %g1
	sll	%g2, %g1, %g1
	ld	[%fp-20], %g2
	or	%g2, %g1, %g1
	st	%g1, [%fp-20]
.LL446:
	ld	[%fp-12], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-12]
.LL445:
	ld	[%fp-12], %g1
	cmp	%g1, 7
	ble	.LL447
	 nop
	ld	[%fp-20], %o0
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
.LL442:
	.word	.LL435
	.word	.LL436
	.word	.LL437
	.word	.LL438
	.word	.LL439
	.word	.LL440
	.word	.LL441
	.previous
	.size	omp_program_main, .-omp_program_main
	.align 4
	.type	test_locks.omp_fn.0, #function
	.proc	020
test_locks.omp_fn.0:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%g0, [%fp-4]
.LL452:
	ld	[%fp+68], %g1
	ld	[%g1+4], %g1
	ld	[%fp-4], %g2
	cmp	%g2, %g1
	bge	.LL455
	 nop
.LL450:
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
	bne	.LL451
	 nop
.LL453:
	ld	[%fp-4], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-4]
	b	.LL452
	 nop
.LL451:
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
	b	.LL453
	 nop
.LL455:
	restore
	jmp	%o7+8
	 nop
	.size	test_locks.omp_fn.0, .-test_locks.omp_fn.0
	.local	expected.2857
	.common	expected.2857,800,4
	.align 4
	.type	loops_in_a_row.omp_fn.1, #function
	.proc	020
loops_in_a_row.omp_fn.1:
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
	be	.LL457
	 nop
.LL459:
	ld	[%fp-12], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %l0
.LL458:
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
	bl	.LL458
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
	bne	.LL459
	 nop
.LL457:
	call	GOMP_loop_end_nowait, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	loops_in_a_row.omp_fn.1, .-loops_in_a_row.omp_fn.1
	.align 4
	.type	nesting_and_tasks.omp_fn.2, #function
	.proc	020
nesting_and_tasks.omp_fn.2:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %g1
	st	%g1, [%fp-4]
	sethi	%hi(nesting_and_tasks.omp_fn.3), %g1
	or	%g1, %lo(nesting_and_tasks.omp_fn.3), %o0
	mov	0, %o1
	mov	0, %o2
	call	GOMP_parallel_start, 0
	 nop
	mov	0, %o0
	call	nesting_and_tasks.omp_fn.3, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %g2
	ld	[%fp-4], %g1
	cmp	%g2, %g1
	bne	.LL462
	 nop
	b	.LL468
	 nop
.LL466:
	ld	[%fp+68], %g1
	ld	[%g1], %g1
	mov	%g1, %o0
	call	fibonacci, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %g2
	ld	[%fp+68], %g1
	ld	[%g1], %g1
	sethi	%hi(answers.2828), %g3
	or	%g3, %lo(answers.2828), %g3
	sll	%g1, 2, %g1
	ld	[%g3+%g1], %g1
	cmp	%g2, %g1
	be	.LL467
	 nop
.LL464:
	sethi	%hi(all_right), %g1
	or	%g1, %lo(all_right), %g1
	st	%g0, [%g1+20]
	b	.LL467
	 nop
.LL462:
	sethi	%hi(all_right), %g1
	or	%g1, %lo(all_right), %g1
	st	%g0, [%g1+20]
	b	.LL466
	 nop
.LL468:
	call	omp_get_level, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 1
	bne	.LL462
	 nop
	b	.LL466
	 nop
.LL467:
	restore
	jmp	%o7+8
	 nop
	.size	nesting_and_tasks.omp_fn.2, .-nesting_and_tasks.omp_fn.2
	.align 4
	.type	nesting_and_tasks.omp_fn.3, #function
	.proc	020
nesting_and_tasks.omp_fn.3:
	save	%sp, -96, %sp
	st	%i0, [%fp+68]
	call	omp_get_level, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 2
	bne	.LL470
	 nop
	b	.LL474
	 nop
.LL472:
	restore
	jmp	%o7+8
	 nop
.LL470:
	sethi	%hi(all_right), %g1
	or	%g1, %lo(all_right), %g1
	st	%g0, [%g1+20]
	b	.LL472
	 nop
.LL474:
	call	omp_get_num_threads, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 1
	bne	.LL470
	 nop
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL470
	 nop
	b	.LL472
	 nop
	.size	nesting_and_tasks.omp_fn.3, .-nesting_and_tasks.omp_fn.3
	.section	".rodata"
	.align 4
	.type	answers.2828, #object
	.size	answers.2828, 32
answers.2828:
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
	.type	fibonacci.omp_fn.4, #function
	.proc	020
fibonacci.omp_fn.4:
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
	.size	fibonacci.omp_fn.4, .-fibonacci.omp_fn.4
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
	.size	fibonacci.omp_fn.5, .-fibonacci.omp_fn.5
	.align 4
	.type	barriers.omp_fn.6, #function
	.proc	020
barriers.omp_fn.6:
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
.LL485:
	ld	[%fp+68], %g1
	ld	[%g1+8], %g1
	ld	[%fp-12], %g2
	cmp	%g2, %g1
	bg	.LL490
	 nop
.LL480:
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
	bg	.LL481
	 nop
.LL488:
	call	GOMP_barrier, 0
	 nop
	call	GOMP_single_copy_start, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	be	.LL482
	 nop
	b	.LL491
	 nop
.LL487:
	call	GOMP_barrier, 0
	 nop
	ld	[%fp-12], %g1
	add	%g1, 85, %g2
	ld	[%fp-8], %g1
	cmp	%g2, %g1
	bne	.LL484
	 nop
.LL486:
	ld	[%fp-12], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-12]
	b	.LL485
	 nop
.LL484:
	sethi	%hi(all_right), %g1
	or	%g1, %lo(all_right), %g1
	st	%g0, [%g1+16]
	b	.LL486
	 nop
.LL491:
	ld	[%g1], %g1
	st	%g1, [%fp-8]
	b	.LL487
	 nop
.LL482:
	ld	[%fp-12], %g1
	add	%g1, 85, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	st	%g1, [%fp-4]
	add	%fp, -4, %g1
	mov	%g1, %o0
	call	GOMP_single_copy_end, 0
	 nop
	b	.LL487
	 nop
.LL481:
	sethi	%hi(all_right), %g1
	or	%g1, %lo(all_right), %g1
	st	%g0, [%g1+16]
	b	.LL488
	 nop
.LL490:
	restore
	jmp	%o7+8
	 nop
	.size	barriers.omp_fn.6, .-barriers.omp_fn.6
	.align 4
	.type	barriers.omp_fn.7, #function
	.proc	020
barriers.omp_fn.7:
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
	be	.LL495
	 nop
.LL493:
	sethi	%hi(all_right), %g1
	or	%g1, %lo(all_right), %g1
	st	%g0, [%g1+16]
.LL495:
	restore
	jmp	%o7+8
	 nop
	.size	barriers.omp_fn.7, .-barriers.omp_fn.7
	.common	.gomp_critical_user_soak_named,4,4
	.align 4
	.type	counters.omp_fn.8, #function
	.proc	020
counters.omp_fn.8:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%g0, [%fp-4]
.LL498:
	ld	[%fp+68], %g1
	ld	[%g1+4], %g1
	ld	[%fp-4], %g2
	cmp	%g2, %g1
	bge	.LL500
	 nop
.LL497:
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
	b	.LL498
	 nop
.LL500:
	restore
	jmp	%o7+8
	 nop
	.size	counters.omp_fn.8, .-counters.omp_fn.8
	.align 4
	.type	chain_of_work_shares.omp_fn.9, #function
	.proc	020
chain_of_work_shares.omp_fn.9:
	save	%sp, -120, %sp
	st	%i0, [%fp+68]
	st	%g0, [%fp-20]
.LL505:
	ld	[%fp+68], %g1
	ld	[%g1+4], %g1
	ld	[%fp-20], %g2
	cmp	%g2, %g1
	bge	.LL520
	 nop
.LL502:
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
	be	.LL503
	 nop
	b	.LL521
	 nop
.LL511:
	ld	[%fp-20], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-20]
	b	.LL505
	 nop
.LL521:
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
	be	.LL506
	 nop
	mov	2, %o0
	call	GOMP_sections_start, 0
	 nop
	mov	%o0, %g1
.LL512:
	cmp	%g1, 1
	be	.LL509
	 nop
	cmp	%g1, 1
	blu	.LL508
	 nop
	cmp	%g1, 2
	be	.LL510
	 nop
	ta	5
.LL508:
	call	GOMP_sections_end_nowait, 0
	 nop
	b	.LL511
	 nop
.LL513:
	call	GOMP_sections_next, 0
	 nop
	mov	%o0, %g1
	b	.LL512
	 nop
.LL510:
	ld	[%fp+68], %g1
	ld	[%g1+20], %l0
	call	GOMP_atomic_start, 0
	 nop
	ld	[%l0], %g1
	add	%g1, 1, %g1
	st	%g1, [%l0]
	call	GOMP_atomic_end, 0
	 nop
	b	.LL513
	 nop
.LL509:
	ld	[%fp+68], %g1
	ld	[%g1+20], %l0
	call	GOMP_atomic_start, 0
	 nop
	ld	[%l0], %g1
	add	%g1, 1, %g1
	st	%g1, [%l0]
	call	GOMP_atomic_end, 0
	 nop
	b	.LL513
	 nop
.LL506:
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
	be	.LL514
	 nop
.LL516:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l1
.LL515:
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
	bl	.LL515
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
	bne	.LL516
	 nop
.LL514:
	call	GOMP_loop_end_nowait, 0
	 nop
	b	.LL511
	 nop
.LL503:
	call	GOMP_single_start, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 1
	bne	.LL511
	 nop
.LL517:
	ld	[%fp+68], %g1
	ld	[%g1+12], %l0
	call	GOMP_atomic_start, 0
	 nop
	ld	[%l0], %g1
	add	%g1, 1, %g1
	st	%g1, [%l0]
	call	GOMP_atomic_end, 0
	 nop
	b	.LL511
	 nop
.LL520:
	restore
	jmp	%o7+8
	 nop
	.size	chain_of_work_shares.omp_fn.9, .-chain_of_work_shares.omp_fn.9
	.align 4
	.type	ordered_loop.omp_fn.10, #function
	.proc	020
ordered_loop.omp_fn.10:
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
	be	.LL523
	 nop
.LL526:
	ld	[%fp-12], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %l0
.LL525:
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
	bne	.LL524
	 nop
.LL527:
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
	bl	.LL525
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
	bne	.LL526
	 nop
	b	.LL523
	 nop
.LL524:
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
	b	.LL527
	 nop
.LL523:
	call	GOMP_loop_end_nowait, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	ordered_loop.omp_fn.10, .-ordered_loop.omp_fn.10
	.align 4
	.type	loops.omp_fn.11, #function
	.proc	020
loops.omp_fn.11:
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
	be	.LL530
	 nop
.LL532:
	ld	[%fp-12], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %l1
.LL531:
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
	bg	.LL531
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
	bne	.LL532
	 nop
.LL530:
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
	.size	loops.omp_fn.11, .-loops.omp_fn.11
	.align 4
	.type	loops.omp_fn.12, #function
	.proc	020
loops.omp_fn.12:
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
	be	.LL535
	 nop
.LL537:
	ld	[%fp-12], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %l1
.LL536:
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
	bl	.LL536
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
	bne	.LL537
	 nop
.LL535:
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
	.section	".rodata"
	.align 4
	.type	kinds.2595, #object
	.size	kinds.2595, 12
kinds.2595:
	.long	1
	.long	2
	.long	3
	.ident	"GCC: (GNU) 4.4.3"
