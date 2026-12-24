	.file	"loop_schedules.c"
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
	be	.LL374
	 nop
	mov	1, %g1
	b	.LL375
	 nop
.LL374:
	ld	[%fp-4], %g2
	ld	[%fp-8], %g1
	or	%g2, %g1, %g1
	mov	%g1, %o0
	ld	[%fp+68], %o1
	call	__ajit_store_word_mmu_bypass__, 0
	 nop
	mov	0, %g1
.LL375:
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
	be	.LL386
	 nop
	sethi	%hi(ipi_program_handler), %g1
	or	%g1, %lo(ipi_program_handler), %g1
	ld	[%fp+68], %g2
	st	%g2, [%g1]
.LL386:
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
	be	.LL391
	 nop
	ld	[%fp-12], %g1
	srl	%g1, 24, %g2
	ld	[%fp+68], %g1
	st	%g2, [%g1]
.LL391:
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
	bne	.LL404
	 nop
	mov	0, %o0
	call	ipi_receive, 0
	 nop
	call	tlb_shootdown_answer, 0
	 nop
	b	.LL409
	 nop
.LL404:
	ld	[%fp-4], %g1
	cmp	%g1, -15
	bne	.LL406
	 nop
	mov	0, %o0
	call	ipi_receive, 0
	 nop
	sethi	%hi(ipi_tick_handler), %g1
	or	%g1, %lo(ipi_tick_handler), %g1
	ld	[%g1], %g1
	cmp	%g1, 0
	be	.LL410
	 nop
	sethi	%hi(ipi_tick_handler), %g1
	or	%g1, %lo(ipi_tick_handler), %g1
	ld	[%g1], %g1
	call	%g1, 0
	 nop
	b	.LL409
	 nop
.LL406:
	sethi	%hi(ipi_program_handler), %g1
	or	%g1, %lo(ipi_program_handler), %g1
	ld	[%g1], %g1
	cmp	%g1, 0
	be	.LL408
	 nop
	sethi	%hi(ipi_program_handler), %g1
	or	%g1, %lo(ipi_program_handler), %g1
	ld	[%g1], %g1
	call	%g1, 0
	 nop
	b	.LL409
	 nop
.LL408:
	mov	0, %o0
	call	ipi_receive, 0
	 nop
	b	.LL409
	 nop
.LL410:
	nop
.LL409:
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
	bgu	.LL412
	 nop
	ld	[%fp+72], %g1
	mov	1, %g2
	sll	%g2, %g1, %g1
	add	%g1, -1, %g1
	b	.LL413
	 nop
.LL412:
	mov	-1, %g1
.LL413:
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
	b	.LL416
	 nop
.LL417:
	ld	[%fp-36], %g1
	sll	%g1, 2, %g1
	ld	[%fp-40], %g2
	add	%g2, %g1, %g1
	st	%g0, [%g1]
	ld	[%fp-36], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-36]
.LL416:
	ld	[%fp-36], %g1
	cmp	%g1, 255
	ble	.LL417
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
	be	.LL418
	 nop
	mov	128, %g1
	b	.LL419
	 nop
.LL418:
	mov	0, %g1
.LL419:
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
	be	.LL420
	 nop
	mov	128, %g1
	b	.LL421
	 nop
.LL420:
	mov	0, %g1
.LL421:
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
	be	.LL424
	 nop
	mov	128, %g1
	b	.LL425
	 nop
.LL424:
	mov	0, %g1
.LL425:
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
	be	.LL428
	 nop
	mov	128, %g1
	b	.LL429
	 nop
.LL428:
	mov	0, %g1
.LL429:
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
	bne	.LL434
	 nop
	mov	0, %o0
	call	build_context, 0
	 nop
.LL434:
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
	sethi	%hi(start_mmu_on_every_core.omp_fn.74), %g3
	or	%g3, %lo(start_mmu_on_every_core.omp_fn.74), %o0
	mov	%g2, %o1
	mov	%g1, %o2
	call	GOMP_parallel_start, 0
	 nop
	add	%fp, -12, %g1
	mov	%g1, %o0
	call	start_mmu_on_every_core.omp_fn.74, 0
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
	bne	.LL436
	 nop
	sethi	%hi(-1160730624), %g1
	or	%g1, 513, %o0
	mov	0, %o1
	call	omp_end_program, 0
	 nop
.LL436:
	restore
	jmp	%o7+8
	 nop
	.size	start_mmu_on_every_core, .-start_mmu_on_every_core
	.local	count
	.common	count,260,4
	.align 4
	.type	clear_count, #function
	.proc	020
clear_count:
	save	%sp, -104, %sp
	st	%g0, [%fp-4]
	b	.LL438
	 nop
.LL439:
	ld	[%fp-4], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g0, [%g2+%g1]
	ld	[%fp-4], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-4]
.LL438:
	ld	[%fp-4], %g1
	cmp	%g1, 64
	ble	.LL439
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	clear_count, .-clear_count
	.align 4
	.type	ran_once, #function
	.proc	04
ran_once:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	st	%i2, [%fp+76]
	mov	1, %g1
	st	%g1, [%fp-8]
	st	%g0, [%fp-12]
	b	.LL442
	 nop
.LL446:
	st	%g0, [%fp-4]
	ld	[%fp+76], %g1
	cmp	%g1, 0
	ble	.LL443
	 nop
	ld	[%fp-12], %g2
	ld	[%fp+68], %g1
	cmp	%g2, %g1
	bl	.LL443
	 nop
	ld	[%fp-12], %g2
	ld	[%fp+72], %g1
	cmp	%g2, %g1
	bge	.LL443
	 nop
	ld	[%fp-12], %g2
	ld	[%fp+68], %g1
	sub	%g2, %g1, %g1
	sra	%g1, 31, %g2
	wr	%g2, 0, %y
	ld	[%fp+76], %g2
	nop
	nop
	sdiv	%g1, %g2, %g3
	ld	[%fp+76], %g2
	smul	%g3, %g2, %g2
	sub	%g1, %g2, %g1
	cmp	%g1, 0
	bne	.LL443
	 nop
	mov	1, %g1
	st	%g1, [%fp-4]
.LL443:
	ld	[%fp+76], %g1
	cmp	%g1, 0
	bge	.LL444
	 nop
	ld	[%fp-12], %g2
	ld	[%fp+68], %g1
	cmp	%g2, %g1
	bg	.LL444
	 nop
	ld	[%fp-12], %g2
	ld	[%fp+72], %g1
	cmp	%g2, %g1
	ble	.LL444
	 nop
	ld	[%fp+68], %g2
	ld	[%fp-12], %g1
	sub	%g2, %g1, %g1
	sra	%g1, 31, %g2
	wr	%g2, 0, %y
	ld	[%fp+76], %g2
	nop
	nop
	sdiv	%g1, %g2, %g3
	ld	[%fp+76], %g2
	smul	%g3, %g2, %g2
	sub	%g1, %g2, %g1
	cmp	%g1, 0
	bne	.LL444
	 nop
	mov	1, %g1
	st	%g1, [%fp-4]
.LL444:
	ld	[%fp-12], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g2
	ld	[%fp-4], %g1
	cmp	%g2, %g1
	be	.LL445
	 nop
	st	%g0, [%fp-8]
.LL445:
	ld	[%fp-12], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-12]
.LL442:
	ld	[%fp-12], %g1
	cmp	%g1, 64
	ble	.LL446
	 nop
	ld	[%fp-8], %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	ran_once, .-ran_once
	.align 4
	.global openmp_test_main
	.type	openmp_test_main, #function
	.proc	04
openmp_test_main:
	save	%sp, -1328, %sp
	st	%g0, [%fp-1184]
	mov	1, %g1
	st	%g1, [%fp-1180]
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.0), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.0), %o0
	mov	0, %o1
	mov	0, %o2
	call	GOMP_parallel_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.0, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	0, %o0
	mov	64, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL449
	 nop
	st	%g0, [%fp-1180]
.LL449:
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.1), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.1), %o0
	mov	0, %o1
	mov	0, %o2
	call	GOMP_parallel_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.1, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	0, %o0
	mov	64, %o1
	mov	3, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL450
	 nop
	st	%g0, [%fp-1180]
.LL450:
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.2), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.2), %o0
	mov	0, %o1
	mov	0, %o2
	call	GOMP_parallel_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.2, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	64, %o0
	mov	0, %o1
	mov	-2, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL451
	 nop
	st	%g0, [%fp-1180]
.LL451:
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.3), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.3), %o0
	mov	0, %o1
	mov	0, %o2
	call	GOMP_parallel_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.3, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	10, %o0
	mov	13, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL452
	 nop
	st	%g0, [%fp-1180]
.LL452:
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.4), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.4), %o0
	mov	0, %o1
	mov	0, %o2
	call	GOMP_parallel_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.4, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	7, %o0
	mov	8, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL453
	 nop
	st	%g0, [%fp-1180]
.LL453:
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.5), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.5), %o0
	mov	0, %o1
	mov	0, %o2
	call	GOMP_parallel_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.5, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	8, %o0
	mov	8, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL454
	 nop
	st	%g0, [%fp-1180]
.LL454:
	ld	[%fp-1180], %g1
	cmp	%g1, 0
	be	.LL455
	 nop
	ld	[%fp-1184], %g1
	or	%g1, 1, %g1
	st	%g1, [%fp-1184]
.LL455:
	mov	1, %g1
	st	%g1, [%fp-1180]
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.6), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.6), %o0
	mov	0, %o1
	mov	0, %o2
	call	GOMP_parallel_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.6, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	0, %o0
	mov	64, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL456
	 nop
	st	%g0, [%fp-1180]
.LL456:
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.7), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.7), %o0
	mov	0, %o1
	mov	0, %o2
	call	GOMP_parallel_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.7, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	0, %o0
	mov	64, %o1
	mov	3, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL457
	 nop
	st	%g0, [%fp-1180]
.LL457:
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.8), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.8), %o0
	mov	0, %o1
	mov	0, %o2
	call	GOMP_parallel_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.8, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	64, %o0
	mov	0, %o1
	mov	-2, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL458
	 nop
	st	%g0, [%fp-1180]
.LL458:
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.9), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.9), %o0
	mov	0, %o1
	mov	0, %o2
	call	GOMP_parallel_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.9, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	10, %o0
	mov	13, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL459
	 nop
	st	%g0, [%fp-1180]
.LL459:
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.10), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.10), %o0
	mov	0, %o1
	mov	0, %o2
	call	GOMP_parallel_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.10, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	7, %o0
	mov	8, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL460
	 nop
	st	%g0, [%fp-1180]
.LL460:
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.11), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.11), %o0
	mov	0, %o1
	mov	0, %o2
	call	GOMP_parallel_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.11, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	8, %o0
	mov	8, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL461
	 nop
	st	%g0, [%fp-1180]
.LL461:
	ld	[%fp-1180], %g1
	cmp	%g1, 0
	be	.LL462
	 nop
	ld	[%fp-1184], %g1
	or	%g1, 2, %g1
	st	%g1, [%fp-1184]
.LL462:
	mov	1, %g1
	st	%g1, [%fp-1180]
	call	clear_count, 0
	 nop
	mov	1, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.12), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.12), %o0
	mov	0, %o1
	mov	0, %o2
	mov	0, %o3
	mov	64, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_dynamic_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.12, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	0, %o0
	mov	64, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL463
	 nop
	st	%g0, [%fp-1180]
.LL463:
	call	clear_count, 0
	 nop
	mov	1, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.13), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.13), %o0
	mov	0, %o1
	mov	0, %o2
	mov	0, %o3
	mov	64, %o4
	mov	3, %o5
	call	GOMP_parallel_loop_dynamic_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.13, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	0, %o0
	mov	64, %o1
	mov	3, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL464
	 nop
	st	%g0, [%fp-1180]
.LL464:
	call	clear_count, 0
	 nop
	mov	1, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.14), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.14), %o0
	mov	0, %o1
	mov	0, %o2
	mov	64, %o3
	mov	0, %o4
	mov	-2, %o5
	call	GOMP_parallel_loop_dynamic_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.14, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	64, %o0
	mov	0, %o1
	mov	-2, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL465
	 nop
	st	%g0, [%fp-1180]
.LL465:
	call	clear_count, 0
	 nop
	mov	1, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.15), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.15), %o0
	mov	0, %o1
	mov	0, %o2
	mov	10, %o3
	mov	13, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_dynamic_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.15, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	10, %o0
	mov	13, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL466
	 nop
	st	%g0, [%fp-1180]
.LL466:
	call	clear_count, 0
	 nop
	mov	1, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.16), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.16), %o0
	mov	0, %o1
	mov	0, %o2
	mov	7, %o3
	mov	8, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_dynamic_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.16, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	7, %o0
	mov	8, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL467
	 nop
	st	%g0, [%fp-1180]
.LL467:
	call	clear_count, 0
	 nop
	mov	1, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.17), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.17), %o0
	mov	0, %o1
	mov	0, %o2
	mov	8, %o3
	mov	8, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_dynamic_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.17, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	8, %o0
	mov	8, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL468
	 nop
	st	%g0, [%fp-1180]
.LL468:
	ld	[%fp-1180], %g1
	cmp	%g1, 0
	be	.LL469
	 nop
	ld	[%fp-1184], %g1
	or	%g1, 4, %g1
	st	%g1, [%fp-1184]
.LL469:
	mov	1, %g1
	st	%g1, [%fp-1180]
	call	clear_count, 0
	 nop
	mov	5, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.18), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.18), %o0
	mov	0, %o1
	mov	0, %o2
	mov	0, %o3
	mov	64, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_dynamic_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.18, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	0, %o0
	mov	64, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL470
	 nop
	st	%g0, [%fp-1180]
.LL470:
	call	clear_count, 0
	 nop
	mov	5, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.19), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.19), %o0
	mov	0, %o1
	mov	0, %o2
	mov	0, %o3
	mov	64, %o4
	mov	3, %o5
	call	GOMP_parallel_loop_dynamic_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.19, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	0, %o0
	mov	64, %o1
	mov	3, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL471
	 nop
	st	%g0, [%fp-1180]
.LL471:
	call	clear_count, 0
	 nop
	mov	5, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.20), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.20), %o0
	mov	0, %o1
	mov	0, %o2
	mov	64, %o3
	mov	0, %o4
	mov	-2, %o5
	call	GOMP_parallel_loop_dynamic_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.20, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	64, %o0
	mov	0, %o1
	mov	-2, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL472
	 nop
	st	%g0, [%fp-1180]
.LL472:
	call	clear_count, 0
	 nop
	mov	5, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.21), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.21), %o0
	mov	0, %o1
	mov	0, %o2
	mov	10, %o3
	mov	13, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_dynamic_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.21, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	10, %o0
	mov	13, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL473
	 nop
	st	%g0, [%fp-1180]
.LL473:
	call	clear_count, 0
	 nop
	mov	5, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.22), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.22), %o0
	mov	0, %o1
	mov	0, %o2
	mov	7, %o3
	mov	8, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_dynamic_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.22, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	7, %o0
	mov	8, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL474
	 nop
	st	%g0, [%fp-1180]
.LL474:
	call	clear_count, 0
	 nop
	mov	5, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.23), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.23), %o0
	mov	0, %o1
	mov	0, %o2
	mov	8, %o3
	mov	8, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_dynamic_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.23, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	8, %o0
	mov	8, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL475
	 nop
	st	%g0, [%fp-1180]
.LL475:
	ld	[%fp-1180], %g1
	cmp	%g1, 0
	be	.LL476
	 nop
	ld	[%fp-1184], %g1
	or	%g1, 8, %g1
	st	%g1, [%fp-1184]
.LL476:
	mov	1, %g1
	st	%g1, [%fp-1180]
	call	clear_count, 0
	 nop
	mov	1, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.24), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.24), %o0
	mov	0, %o1
	mov	0, %o2
	mov	0, %o3
	mov	64, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_guided_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.24, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	0, %o0
	mov	64, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL477
	 nop
	st	%g0, [%fp-1180]
.LL477:
	call	clear_count, 0
	 nop
	mov	1, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.25), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.25), %o0
	mov	0, %o1
	mov	0, %o2
	mov	0, %o3
	mov	64, %o4
	mov	3, %o5
	call	GOMP_parallel_loop_guided_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.25, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	0, %o0
	mov	64, %o1
	mov	3, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL478
	 nop
	st	%g0, [%fp-1180]
.LL478:
	call	clear_count, 0
	 nop
	mov	1, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.26), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.26), %o0
	mov	0, %o1
	mov	0, %o2
	mov	64, %o3
	mov	0, %o4
	mov	-2, %o5
	call	GOMP_parallel_loop_guided_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.26, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	64, %o0
	mov	0, %o1
	mov	-2, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL479
	 nop
	st	%g0, [%fp-1180]
.LL479:
	call	clear_count, 0
	 nop
	mov	1, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.27), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.27), %o0
	mov	0, %o1
	mov	0, %o2
	mov	10, %o3
	mov	13, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_guided_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.27, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	10, %o0
	mov	13, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL480
	 nop
	st	%g0, [%fp-1180]
.LL480:
	call	clear_count, 0
	 nop
	mov	1, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.28), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.28), %o0
	mov	0, %o1
	mov	0, %o2
	mov	7, %o3
	mov	8, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_guided_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.28, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	7, %o0
	mov	8, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL481
	 nop
	st	%g0, [%fp-1180]
.LL481:
	call	clear_count, 0
	 nop
	mov	1, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.29), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.29), %o0
	mov	0, %o1
	mov	0, %o2
	mov	8, %o3
	mov	8, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_guided_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.29, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	8, %o0
	mov	8, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL482
	 nop
	st	%g0, [%fp-1180]
.LL482:
	ld	[%fp-1180], %g1
	cmp	%g1, 0
	be	.LL483
	 nop
	ld	[%fp-1184], %g1
	or	%g1, 16, %g1
	st	%g1, [%fp-1184]
.LL483:
	mov	1, %g1
	st	%g1, [%fp-1180]
	call	clear_count, 0
	 nop
	mov	2, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.30), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.30), %o0
	mov	0, %o1
	mov	0, %o2
	mov	0, %o3
	mov	64, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_guided_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.30, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	0, %o0
	mov	64, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL484
	 nop
	st	%g0, [%fp-1180]
.LL484:
	call	clear_count, 0
	 nop
	mov	2, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.31), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.31), %o0
	mov	0, %o1
	mov	0, %o2
	mov	0, %o3
	mov	64, %o4
	mov	3, %o5
	call	GOMP_parallel_loop_guided_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.31, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	0, %o0
	mov	64, %o1
	mov	3, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL485
	 nop
	st	%g0, [%fp-1180]
.LL485:
	call	clear_count, 0
	 nop
	mov	2, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.32), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.32), %o0
	mov	0, %o1
	mov	0, %o2
	mov	64, %o3
	mov	0, %o4
	mov	-2, %o5
	call	GOMP_parallel_loop_guided_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.32, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	64, %o0
	mov	0, %o1
	mov	-2, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL486
	 nop
	st	%g0, [%fp-1180]
.LL486:
	call	clear_count, 0
	 nop
	mov	2, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.33), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.33), %o0
	mov	0, %o1
	mov	0, %o2
	mov	10, %o3
	mov	13, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_guided_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.33, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	10, %o0
	mov	13, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL487
	 nop
	st	%g0, [%fp-1180]
.LL487:
	call	clear_count, 0
	 nop
	mov	2, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.34), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.34), %o0
	mov	0, %o1
	mov	0, %o2
	mov	7, %o3
	mov	8, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_guided_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.34, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	7, %o0
	mov	8, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL488
	 nop
	st	%g0, [%fp-1180]
.LL488:
	call	clear_count, 0
	 nop
	mov	2, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.35), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.35), %o0
	mov	0, %o1
	mov	0, %o2
	mov	8, %o3
	mov	8, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_guided_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.35, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	8, %o0
	mov	8, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL489
	 nop
	st	%g0, [%fp-1180]
.LL489:
	ld	[%fp-1180], %g1
	cmp	%g1, 0
	be	.LL490
	 nop
	ld	[%fp-1184], %g1
	or	%g1, 32, %g1
	st	%g1, [%fp-1184]
.LL490:
	mov	1, %g1
	st	%g1, [%fp-860]
	mov	1, %o0
	mov	4, %o1
	call	omp_set_schedule, 0
	 nop
	add	%fp, -1204, %g2
	add	%fp, -1208, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	omp_get_schedule, 0
	 nop
	ld	[%fp-1204], %g1
	cmp	%g1, 1
	bne	.LL491
	 nop
	ld	[%fp-1208], %g1
	cmp	%g1, 4
	be	.LL492
	 nop
.LL491:
	st	%g0, [%fp-860]
.LL492:
	mov	1, %g1
	st	%g1, [%fp-1180]
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.36), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.36), %o0
	mov	0, %o1
	mov	0, %o2
	mov	0, %o3
	mov	64, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_runtime_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.36, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	0, %o0
	mov	64, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL493
	 nop
	st	%g0, [%fp-1180]
.LL493:
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.37), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.37), %o0
	mov	0, %o1
	mov	0, %o2
	mov	0, %o3
	mov	64, %o4
	mov	3, %o5
	call	GOMP_parallel_loop_runtime_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.37, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	0, %o0
	mov	64, %o1
	mov	3, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL494
	 nop
	st	%g0, [%fp-1180]
.LL494:
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.38), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.38), %o0
	mov	0, %o1
	mov	0, %o2
	mov	64, %o3
	mov	0, %o4
	mov	-2, %o5
	call	GOMP_parallel_loop_runtime_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.38, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	64, %o0
	mov	0, %o1
	mov	-2, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL495
	 nop
	st	%g0, [%fp-1180]
.LL495:
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.39), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.39), %o0
	mov	0, %o1
	mov	0, %o2
	mov	10, %o3
	mov	13, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_runtime_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.39, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	10, %o0
	mov	13, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL496
	 nop
	st	%g0, [%fp-1180]
.LL496:
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.40), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.40), %o0
	mov	0, %o1
	mov	0, %o2
	mov	7, %o3
	mov	8, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_runtime_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.40, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	7, %o0
	mov	8, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL497
	 nop
	st	%g0, [%fp-1180]
.LL497:
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.41), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.41), %o0
	mov	0, %o1
	mov	0, %o2
	mov	8, %o3
	mov	8, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_runtime_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.41, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	8, %o0
	mov	8, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL498
	 nop
	st	%g0, [%fp-1180]
.LL498:
	ld	[%fp-1180], %g1
	cmp	%g1, 0
	bne	.LL499
	 nop
	st	%g0, [%fp-860]
.LL499:
	mov	1, %o0
	mov	0, %o1
	call	omp_set_schedule, 0
	 nop
	mov	1, %g1
	st	%g1, [%fp-1180]
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.42), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.42), %o0
	mov	0, %o1
	mov	0, %o2
	mov	0, %o3
	mov	64, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_runtime_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.42, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	0, %o0
	mov	64, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL500
	 nop
	st	%g0, [%fp-1180]
.LL500:
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.43), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.43), %o0
	mov	0, %o1
	mov	0, %o2
	mov	0, %o3
	mov	64, %o4
	mov	3, %o5
	call	GOMP_parallel_loop_runtime_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.43, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	0, %o0
	mov	64, %o1
	mov	3, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL501
	 nop
	st	%g0, [%fp-1180]
.LL501:
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.44), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.44), %o0
	mov	0, %o1
	mov	0, %o2
	mov	64, %o3
	mov	0, %o4
	mov	-2, %o5
	call	GOMP_parallel_loop_runtime_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.44, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	64, %o0
	mov	0, %o1
	mov	-2, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL502
	 nop
	st	%g0, [%fp-1180]
.LL502:
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.45), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.45), %o0
	mov	0, %o1
	mov	0, %o2
	mov	10, %o3
	mov	13, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_runtime_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.45, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	10, %o0
	mov	13, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL503
	 nop
	st	%g0, [%fp-1180]
.LL503:
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.46), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.46), %o0
	mov	0, %o1
	mov	0, %o2
	mov	7, %o3
	mov	8, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_runtime_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.46, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	7, %o0
	mov	8, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL504
	 nop
	st	%g0, [%fp-1180]
.LL504:
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.47), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.47), %o0
	mov	0, %o1
	mov	0, %o2
	mov	8, %o3
	mov	8, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_runtime_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.47, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	8, %o0
	mov	8, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL505
	 nop
	st	%g0, [%fp-1180]
.LL505:
	ld	[%fp-1180], %g1
	cmp	%g1, 0
	bne	.LL506
	 nop
	st	%g0, [%fp-860]
.LL506:
	mov	2, %o0
	mov	3, %o1
	call	omp_set_schedule, 0
	 nop
	mov	1, %g1
	st	%g1, [%fp-1180]
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.48), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.48), %o0
	mov	0, %o1
	mov	0, %o2
	mov	0, %o3
	mov	64, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_runtime_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.48, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	0, %o0
	mov	64, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL507
	 nop
	st	%g0, [%fp-1180]
.LL507:
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.49), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.49), %o0
	mov	0, %o1
	mov	0, %o2
	mov	0, %o3
	mov	64, %o4
	mov	3, %o5
	call	GOMP_parallel_loop_runtime_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.49, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	0, %o0
	mov	64, %o1
	mov	3, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL508
	 nop
	st	%g0, [%fp-1180]
.LL508:
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.50), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.50), %o0
	mov	0, %o1
	mov	0, %o2
	mov	64, %o3
	mov	0, %o4
	mov	-2, %o5
	call	GOMP_parallel_loop_runtime_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.50, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	64, %o0
	mov	0, %o1
	mov	-2, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL509
	 nop
	st	%g0, [%fp-1180]
.LL509:
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.51), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.51), %o0
	mov	0, %o1
	mov	0, %o2
	mov	10, %o3
	mov	13, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_runtime_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.51, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	10, %o0
	mov	13, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL510
	 nop
	st	%g0, [%fp-1180]
.LL510:
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.52), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.52), %o0
	mov	0, %o1
	mov	0, %o2
	mov	7, %o3
	mov	8, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_runtime_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.52, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	7, %o0
	mov	8, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL511
	 nop
	st	%g0, [%fp-1180]
.LL511:
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.53), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.53), %o0
	mov	0, %o1
	mov	0, %o2
	mov	8, %o3
	mov	8, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_runtime_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.53, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	8, %o0
	mov	8, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL512
	 nop
	st	%g0, [%fp-1180]
.LL512:
	ld	[%fp-1180], %g1
	cmp	%g1, 0
	bne	.LL513
	 nop
	st	%g0, [%fp-860]
.LL513:
	mov	3, %o0
	mov	2, %o1
	call	omp_set_schedule, 0
	 nop
	mov	1, %g1
	st	%g1, [%fp-1180]
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.54), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.54), %o0
	mov	0, %o1
	mov	0, %o2
	mov	0, %o3
	mov	64, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_runtime_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.54, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	0, %o0
	mov	64, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL514
	 nop
	st	%g0, [%fp-1180]
.LL514:
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.55), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.55), %o0
	mov	0, %o1
	mov	0, %o2
	mov	0, %o3
	mov	64, %o4
	mov	3, %o5
	call	GOMP_parallel_loop_runtime_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.55, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	0, %o0
	mov	64, %o1
	mov	3, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL515
	 nop
	st	%g0, [%fp-1180]
.LL515:
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.56), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.56), %o0
	mov	0, %o1
	mov	0, %o2
	mov	64, %o3
	mov	0, %o4
	mov	-2, %o5
	call	GOMP_parallel_loop_runtime_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.56, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	64, %o0
	mov	0, %o1
	mov	-2, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL516
	 nop
	st	%g0, [%fp-1180]
.LL516:
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.57), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.57), %o0
	mov	0, %o1
	mov	0, %o2
	mov	10, %o3
	mov	13, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_runtime_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.57, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	10, %o0
	mov	13, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL517
	 nop
	st	%g0, [%fp-1180]
.LL517:
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.58), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.58), %o0
	mov	0, %o1
	mov	0, %o2
	mov	7, %o3
	mov	8, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_runtime_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.58, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	7, %o0
	mov	8, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL518
	 nop
	st	%g0, [%fp-1180]
.LL518:
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.59), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.59), %o0
	mov	0, %o1
	mov	0, %o2
	mov	8, %o3
	mov	8, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_runtime_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.59, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	8, %o0
	mov	8, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL519
	 nop
	st	%g0, [%fp-1180]
.LL519:
	ld	[%fp-1180], %g1
	cmp	%g1, 0
	bne	.LL520
	 nop
	st	%g0, [%fp-860]
.LL520:
	ld	[%fp-860], %g1
	cmp	%g1, 0
	be	.LL521
	 nop
	ld	[%fp-1184], %g1
	or	%g1, 64, %g1
	st	%g1, [%fp-1184]
.LL521:
	mov	1, %g1
	st	%g1, [%fp-648]
	call	clear_count, 0
	 nop
	mov	2, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.60), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.60), %o0
	mov	0, %o1
	mov	0, %o2
	mov	0, %o3
	mov	64, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_dynamic_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.60, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	0, %o0
	mov	64, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL522
	 nop
	st	%g0, [%fp-648]
.LL522:
	call	clear_count, 0
	 nop
	mov	1, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.61), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.61), %o0
	mov	0, %o1
	mov	0, %o2
	mov	0, %o3
	mov	64, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_guided_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.61, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	0, %o0
	mov	64, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL523
	 nop
	st	%g0, [%fp-648]
.LL523:
	mov	1, %o0
	mov	2, %o1
	call	omp_set_schedule, 0
	 nop
	call	clear_count, 0
	 nop
	sethi	%hi(openmp_test_main.omp_fn.62), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.62), %o0
	mov	0, %o1
	mov	0, %o2
	mov	0, %o3
	mov	64, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_runtime_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.62, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	0, %o0
	mov	64, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL524
	 nop
	st	%g0, [%fp-648]
.LL524:
	call	clear_count, 0
	 nop
	mov	1, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.63), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.63), %o0
	mov	0, %o1
	mov	2, %o2
	mov	0, %o3
	mov	64, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_dynamic_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.63, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	0, %o0
	mov	64, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL525
	 nop
	st	%g0, [%fp-648]
.LL525:
	call	clear_count, 0
	 nop
	mov	3, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.64), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.64), %o0
	mov	0, %o1
	mov	3, %o2
	mov	0, %o3
	mov	64, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_guided_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.64, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	0, %o0
	mov	64, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL526
	 nop
	st	%g0, [%fp-648]
.LL526:
	call	clear_count, 0
	 nop
	mov	1, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.65), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.65), %o0
	mov	0, %o1
	mov	1, %o2
	mov	0, %o3
	mov	64, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_dynamic_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.65, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	0, %o0
	mov	64, %o1
	mov	1, %o2
	call	ran_once, 0
	 nop
	mov	%o0, %g1
	cmp	%g1, 0
	bne	.LL527
	 nop
	st	%g0, [%fp-648]
.LL527:
	ld	[%fp-648], %g1
	cmp	%g1, 0
	be	.LL528
	 nop
	ld	[%fp-1184], %g1
	or	%g1, 128, %g1
	st	%g1, [%fp-1184]
.LL528:
	mov	1, %g1
	st	%g1, [%fp-596]
	sethi	%hi(openmp_test_main.omp_fn.66), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.66), %o0
	mov	0, %o1
	mov	0, %o2
	call	GOMP_parallel_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.66, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	st	%g0, [%fp-588]
	st	%g0, [%fp-584]
	sethi	%hi(owner.3216), %g1
	or	%g1, %lo(owner.3216), %g1
	ld	[%g1], %g1
	cmp	%g1, 0
	be	.LL529
	 nop
	st	%g0, [%fp-596]
.LL529:
	st	%g0, [%fp-1176]
	b	.LL530
	 nop
.LL535:
	ld	[%fp-1176], %g1
	sethi	%hi(owner.3216), %g2
	or	%g2, %lo(owner.3216), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g2
	ld	[%fp-584], %g1
	cmp	%g2, %g1
	bne	.LL531
	 nop
	ld	[%fp-588], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-588]
	b	.LL532
	 nop
.LL531:
	ld	[%fp-1176], %g1
	sethi	%hi(owner.3216), %g2
	or	%g2, %lo(owner.3216), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g2
	ld	[%fp-584], %g1
	add	%g1, 1, %g1
	cmp	%g2, %g1
	be	.LL533
	 nop
	st	%g0, [%fp-596]
.LL533:
	ld	[%fp-1176], %g1
	sethi	%hi(owner.3216), %g2
	or	%g2, %lo(owner.3216), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-584]
	mov	1, %g1
	st	%g1, [%fp-588]
.LL532:
	ld	[%fp-588], %g1
	cmp	%g1, 3
	ble	.LL534
	 nop
	st	%g0, [%fp-596]
.LL534:
	ld	[%fp-1176], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-1176]
.LL530:
	ld	[%fp-1176], %g1
	cmp	%g1, 9
	ble	.LL535
	 nop
	sethi	%hi(openmp_test_main.omp_fn.67), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.67), %o0
	mov	0, %o1
	mov	0, %o2
	call	GOMP_parallel_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.67, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	st	%g0, [%fp-1176]
	b	.LL536
	 nop
.LL538:
	ld	[%fp-1176], %g1
	sethi	%hi(owner.3216), %g2
	or	%g2, %lo(owner.3216), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g3
	ld	[%fp-1176], %g1
	srl	%g1, 31, %g2
	add	%g2, %g1, %g1
	sra	%g1, 1, %g1
	mov	%g1, %g2
	sra	%g2, 31, %g1
	srl	%g1, 30, %g1
	add	%g2, %g1, %g2
	and	%g2, 3, %g2
	sub	%g2, %g1, %g1
	cmp	%g3, %g1
	be	.LL537
	 nop
	st	%g0, [%fp-596]
.LL537:
	ld	[%fp-1176], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-1176]
.LL536:
	ld	[%fp-1176], %g1
	cmp	%g1, 9
	ble	.LL538
	 nop
	ld	[%fp-596], %g1
	cmp	%g1, 0
	be	.LL539
	 nop
	ld	[%fp-1184], %g1
	or	%g1, 256, %g1
	st	%g1, [%fp-1184]
.LL539:
	st	%g0, [%fp-576]
	ld	[%fp-576], %g1
	st	%g1, [%fp-1200]
	add	%fp, -1200, %g1
	sethi	%hi(openmp_test_main.omp_fn.68), %g2
	or	%g2, %lo(openmp_test_main.omp_fn.68), %o0
	mov	%g1, %o1
	mov	0, %o2
	call	GOMP_parallel_start, 0
	 nop
	add	%fp, -1200, %g1
	mov	%g1, %o0
	call	openmp_test_main.omp_fn.68, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	ld	[%fp-1200], %g1
	st	%g1, [%fp-576]
	ld	[%fp-576], %g2
	sethi	%hi(4096), %g1
	or	%g1, 954, %g1
	cmp	%g2, %g1
	bne	.LL540
	 nop
	ld	[%fp-1184], %g1
	or	%g1, 512, %g1
	st	%g1, [%fp-1184]
.LL540:
	mov	5, %g1
	st	%g1, [%fp-1212]
	mov	2, %g1
	st	%g1, [%fp-1216]
	st	%g0, [%fp-1220]
	ld	[%fp-1212], %g1
	st	%g1, [%fp-1196]
	ld	[%fp-1216], %g1
	st	%g1, [%fp-1192]
	ld	[%fp-1220], %g1
	st	%g1, [%fp-1188]
	add	%fp, -1196, %g1
	sethi	%hi(openmp_test_main.omp_fn.69), %g2
	or	%g2, %lo(openmp_test_main.omp_fn.69), %o0
	mov	%g1, %o1
	mov	0, %o2
	call	GOMP_parallel_start, 0
	 nop
	add	%fp, -1196, %g1
	mov	%g1, %o0
	call	openmp_test_main.omp_fn.69, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	ld	[%fp-1196], %g1
	st	%g1, [%fp-1212]
	ld	[%fp-1192], %g1
	st	%g1, [%fp-1216]
	ld	[%fp-1188], %g1
	st	%g1, [%fp-1220]
	ld	[%fp-1220], %g1
	cmp	%g1, 0
	bne	.LL541
	 nop
	ld	[%fp-1184], %g1
	or	%g1, 1024, %g1
	st	%g1, [%fp-1184]
.LL541:
	mov	1, %g1
	st	%g1, [%fp-540]
	mov	1, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.70), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.70), %o0
	mov	0, %o1
	mov	0, %o2
	mov	0, %o3
	mov	40, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_guided_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.70, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	1, %g1
	st	%g1, [%fp-1176]
	b	.LL542
	 nop
.LL544:
	ld	[%fp-1176], %g1
	sethi	%hi(owner.3230), %g2
	or	%g2, %lo(owner.3230), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g2
	sethi	%hi(owner.3230), %g1
	or	%g1, %lo(owner.3230), %g1
	ld	[%g1], %g1
	cmp	%g2, %g1
	be	.LL543
	 nop
	st	%g0, [%fp-540]
.LL543:
	ld	[%fp-1176], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-1176]
.LL542:
	ld	[%fp-1176], %g1
	cmp	%g1, 9
	ble	.LL544
	 nop
	ld	[%fp-540], %g1
	cmp	%g1, 0
	be	.LL545
	 nop
	ld	[%fp-1184], %g1
	or	%g1, 2048, %g1
	st	%g1, [%fp-1184]
.LL545:
	mov	1, %g1
	st	%g1, [%fp-520]
	sethi	%hi(openmp_test_main.omp_fn.71), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.71), %o0
	mov	0, %o1
	mov	0, %o2
	call	GOMP_parallel_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.71, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	2, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.72), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.72), %o0
	mov	0, %o1
	mov	0, %o2
	mov	0, %o3
	mov	30, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_dynamic_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.72, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	mov	1, %g1
	st	%g1, [%sp+92]
	sethi	%hi(openmp_test_main.omp_fn.73), %g1
	or	%g1, %lo(openmp_test_main.omp_fn.73), %o0
	mov	0, %o1
	mov	0, %o2
	mov	0, %o3
	mov	30, %o4
	mov	1, %o5
	call	GOMP_parallel_loop_guided_start, 0
	 nop
	mov	0, %o0
	call	openmp_test_main.omp_fn.73, 0
	 nop
	call	GOMP_parallel_end, 0
	 nop
	st	%g0, [%fp-1176]
	b	.LL546
	 nop
.LL550:
	st	%g0, [%fp-524]
	b	.LL547
	 nop
.LL549:
	ld	[%fp-1176], %g2
	ld	[%fp-524], %g4
	sethi	%hi(cell.3239), %g1
	or	%g1, %lo(cell.3239), %g3
	mov	%g2, %g1
	sll	%g1, 2, %g1
	add	%g1, %g2, %g1
	add	%g1, %g4, %g1
	sll	%g1, 2, %g1
	ld	[%g3+%g1], %g1
	cmp	%g1, 3
	be	.LL548
	 nop
	st	%g0, [%fp-520]
.LL548:
	ld	[%fp-524], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-524]
.LL547:
	ld	[%fp-524], %g1
	cmp	%g1, 4
	ble	.LL549
	 nop
	ld	[%fp-1176], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-1176]
.LL546:
	ld	[%fp-1176], %g1
	cmp	%g1, 5
	ble	.LL550
	 nop
	ld	[%fp-520], %g1
	cmp	%g1, 0
	be	.LL551
	 nop
	ld	[%fp-1184], %g2
	sethi	%hi(4096), %g1
	or	%g2, %g1, %g1
	st	%g1, [%fp-1184]
.LL551:
	ld	[%fp-1184], %o0
	mov	13, %o1
	call	report, 0
	 nop
	mov	0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main, .-openmp_test_main
	.align 4
	.global omp_program_main
	.type	omp_program_main, #function
	.proc	04
omp_program_main:
	save	%sp, -96, %sp
	mov	0, %o0
	mov	0, %o1
	call	start_mmu_on_every_core, 0
	 nop
	call	openmp_test_main, 0
	 nop
	mov	%o0, %g1
	mov	%g1, %i0
	restore
	jmp	%o7+8
	 nop
	.size	omp_program_main, .-omp_program_main
	.align 4
	.type	openmp_test_main.omp_fn.0, #function
	.proc	020
openmp_test_main.omp_fn.0:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	call	omp_get_num_threads, 0
	 nop
	mov	%o0, %l0
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %g3
	mov	64, %g1
	sra	%g1, 31, %g2
	wr	%g2, 0, %y
	nop
	nop
	nop
	sdiv	%g1, %l0, %g1
	smul	%g1, %l0, %g2
	xor	%g2, 64, %g2
	subcc	%g0, %g2, %g0
	addx	%g0, 0, %g2
	add	%g2, %g1, %g2
	smul	%g2, %g3, %g1
	add	%g1, %g2, %g2
	mov	%g2, %l0
	cmp	%l0, 64
	ble	.LL556
	 nop
	mov	64, %l0
.LL556:
	cmp	%g1, %l0
	bge	.LL559
	 nop
	st	%g1, [%fp-8]
.LL558:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL558
	 nop
.LL559:
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.0, .-openmp_test_main.omp_fn.0
	.align 4
	.type	openmp_test_main.omp_fn.1, #function
	.proc	020
openmp_test_main.omp_fn.1:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	call	omp_get_num_threads, 0
	 nop
	mov	%o0, %l0
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %g2
	mov	22, %g1
	sra	%g1, 31, %g3
	wr	%g3, 0, %y
	nop
	nop
	nop
	sdiv	%g1, %l0, %g1
	smul	%g1, %l0, %g3
	xor	%g3, 22, %g3
	subcc	%g0, %g3, %g0
	addx	%g0, 0, %g3
	add	%g3, %g1, %g1
	smul	%g1, %g2, %g2
	add	%g2, %g1, %g1
	cmp	%g1, 22
	ble	.LL561
	 nop
	mov	22, %g1
.LL561:
	cmp	%g2, %g1
	bge	.LL562
	 nop
	mov	%g2, %g3
	add	%g3, %g3, %g3
	add	%g3, %g2, %g2
	st	%g2, [%fp-8]
	mov	%g1, %g2
	add	%g2, %g2, %g2
	add	%g2, %g1, %l0
.LL563:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 3, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL563
	 nop
.LL562:
	call	GOMP_barrier, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.1, .-openmp_test_main.omp_fn.1
	.align 4
	.type	openmp_test_main.omp_fn.2, #function
	.proc	020
openmp_test_main.omp_fn.2:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	call	omp_get_num_threads, 0
	 nop
	mov	%o0, %l0
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %g2
	mov	32, %g1
	sra	%g1, 31, %g3
	wr	%g3, 0, %y
	nop
	nop
	nop
	sdiv	%g1, %l0, %g1
	smul	%g1, %l0, %g3
	xor	%g3, 32, %g3
	subcc	%g0, %g3, %g0
	addx	%g0, 0, %g3
	add	%g3, %g1, %g1
	smul	%g1, %g2, %g2
	add	%g2, %g1, %g1
	cmp	%g1, 32
	ble	.LL566
	 nop
	mov	32, %g1
.LL566:
	cmp	%g2, %g1
	bge	.LL567
	 nop
	mov	32, %g3
	sub	%g3, %g2, %g2
	add	%g2, %g2, %g2
	st	%g2, [%fp-8]
	mov	32, %g2
	sub	%g2, %g1, %g1
	add	%g1, %g1, %g1
	mov	%g1, %l0
.LL568:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, -2, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bg	.LL568
	 nop
.LL567:
	call	GOMP_barrier, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.2, .-openmp_test_main.omp_fn.2
	.align 4
	.type	openmp_test_main.omp_fn.3, #function
	.proc	020
openmp_test_main.omp_fn.3:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	call	omp_get_num_threads, 0
	 nop
	mov	%o0, %l0
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %g2
	mov	3, %g1
	sra	%g1, 31, %g3
	wr	%g3, 0, %y
	nop
	nop
	nop
	sdiv	%g1, %l0, %g1
	smul	%g1, %l0, %g3
	xor	%g3, 3, %g3
	subcc	%g0, %g3, %g0
	addx	%g0, 0, %g3
	add	%g3, %g1, %g1
	smul	%g1, %g2, %g2
	add	%g2, %g1, %g1
	cmp	%g1, 3
	ble	.LL571
	 nop
	mov	3, %g1
.LL571:
	cmp	%g2, %g1
	bge	.LL572
	 nop
	add	%g2, 10, %g2
	st	%g2, [%fp-8]
	add	%g1, 10, %l0
.LL573:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL573
	 nop
.LL572:
	call	GOMP_barrier, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.3, .-openmp_test_main.omp_fn.3
	.align 4
	.type	openmp_test_main.omp_fn.4, #function
	.proc	020
openmp_test_main.omp_fn.4:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	call	omp_get_num_threads, 0
	 nop
	mov	%o0, %l0
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %g2
	mov	1, %g1
	sra	%g1, 31, %g3
	wr	%g3, 0, %y
	nop
	nop
	nop
	sdiv	%g1, %l0, %g1
	smul	%g1, %l0, %g3
	xor	%g3, 1, %g3
	subcc	%g0, %g3, %g0
	addx	%g0, 0, %g3
	add	%g3, %g1, %g1
	smul	%g1, %g2, %g2
	add	%g2, %g1, %g1
	cmp	%g1, 0
	ble	.LL576
	 nop
	mov	1, %g1
.LL576:
	cmp	%g2, %g1
	bge	.LL577
	 nop
	add	%g2, 7, %g2
	st	%g2, [%fp-8]
	add	%g1, 7, %l0
.LL578:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL578
	 nop
.LL577:
	call	GOMP_barrier, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.4, .-openmp_test_main.omp_fn.4
	.align 4
	.type	openmp_test_main.omp_fn.5, #function
	.proc	020
openmp_test_main.omp_fn.5:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	call	omp_get_num_threads, 0
	 nop
	mov	%o0, %l0
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %g2
	mov	0, %g1
	sra	%g1, 31, %g3
	wr	%g3, 0, %y
	nop
	nop
	nop
	sdiv	%g1, %l0, %g1
	smul	%g1, %l0, %g3
	xor	%g3, 0, %g3
	subcc	%g0, %g3, %g0
	addx	%g0, 0, %g3
	add	%g3, %g1, %g1
	smul	%g1, %g2, %g2
	add	%g2, %g1, %g1
	cmp	%g1, 0
	ble	.LL581
	 nop
	mov	0, %g1
.LL581:
	cmp	%g2, %g1
	bge	.LL582
	 nop
	add	%g2, 8, %g2
	st	%g2, [%fp-8]
	add	%g1, 8, %l0
.LL583:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL583
	 nop
.LL582:
	call	GOMP_barrier, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.5, .-openmp_test_main.omp_fn.5
	.align 4
	.type	openmp_test_main.omp_fn.6, #function
	.proc	020
openmp_test_main.omp_fn.6:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	call	omp_get_num_threads, 0
	 nop
	mov	%o0, %l3
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %l2
	mov	0, %l0
.LL589:
	smul	%l0, %l3, %g1
	add	%g1, %l2, %g1
	mov	%g1, %g2
	add	%g2, %g2, %g2
	add	%g2, %g1, %g1
	add	%g1, 3, %g2
	mov	%g2, %l1
	cmp	%l1, 64
	ble	.LL586
	 nop
	mov	64, %l1
.LL586:
	cmp	%g1, 64
	bge	.LL590
	 nop
	st	%g1, [%fp-8]
.LL588:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l1
	bl	.LL588
	 nop
	add	%l0, 1, %l0
	b	.LL589
	 nop
.LL590:
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.6, .-openmp_test_main.omp_fn.6
	.align 4
	.type	openmp_test_main.omp_fn.7, #function
	.proc	020
openmp_test_main.omp_fn.7:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	call	omp_get_num_threads, 0
	 nop
	mov	%o0, %l2
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %l1
	mov	0, %l0
.LL595:
	smul	%l0, %l2, %g1
	add	%g1, %l1, %g1
	mov	%g1, %g2
	add	%g2, %g2, %g2
	add	%g2, %g1, %g2
	add	%g2, 3, %g1
	cmp	%g1, 22
	ble	.LL592
	 nop
	mov	22, %g1
.LL592:
	cmp	%g2, 22
	bge	.LL593
	 nop
	mov	%g2, %g3
	add	%g3, %g3, %g3
	add	%g3, %g2, %g2
	st	%g2, [%fp-8]
	mov	%g1, %g2
	add	%g2, %g2, %g2
	add	%g2, %g1, %l3
.LL594:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 3, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l3
	bl	.LL594
	 nop
	add	%l0, 1, %l0
	b	.LL595
	 nop
.LL593:
	call	GOMP_barrier, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.7, .-openmp_test_main.omp_fn.7
	.align 4
	.type	openmp_test_main.omp_fn.8, #function
	.proc	020
openmp_test_main.omp_fn.8:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	call	omp_get_num_threads, 0
	 nop
	mov	%o0, %l2
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %l1
	mov	0, %l0
.LL601:
	smul	%l0, %l2, %g1
	add	%g1, %l1, %g1
	mov	%g1, %g2
	add	%g2, %g2, %g2
	add	%g2, %g1, %g2
	add	%g2, 3, %g1
	cmp	%g1, 32
	ble	.LL598
	 nop
	mov	32, %g1
.LL598:
	cmp	%g2, 32
	bge	.LL599
	 nop
	mov	32, %g3
	sub	%g3, %g2, %g2
	add	%g2, %g2, %g2
	st	%g2, [%fp-8]
	mov	32, %g2
	sub	%g2, %g1, %g1
	add	%g1, %g1, %g1
	mov	%g1, %l3
.LL600:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, -2, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l3
	bg	.LL600
	 nop
	add	%l0, 1, %l0
	b	.LL601
	 nop
.LL599:
	call	GOMP_barrier, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.8, .-openmp_test_main.omp_fn.8
	.align 4
	.type	openmp_test_main.omp_fn.9, #function
	.proc	020
openmp_test_main.omp_fn.9:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	call	omp_get_num_threads, 0
	 nop
	mov	%o0, %l2
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %l1
	mov	0, %l0
.LL607:
	smul	%l0, %l2, %g1
	add	%g1, %l1, %g1
	mov	%g1, %g2
	add	%g2, %g2, %g2
	add	%g2, %g1, %g2
	add	%g2, 3, %g1
	cmp	%g1, 3
	ble	.LL604
	 nop
	mov	3, %g1
.LL604:
	cmp	%g2, 3
	bge	.LL605
	 nop
	add	%g2, 10, %g2
	st	%g2, [%fp-8]
	add	%g1, 10, %l3
.LL606:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l3
	bl	.LL606
	 nop
	add	%l0, 1, %l0
	b	.LL607
	 nop
.LL605:
	call	GOMP_barrier, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.9, .-openmp_test_main.omp_fn.9
	.align 4
	.type	openmp_test_main.omp_fn.10, #function
	.proc	020
openmp_test_main.omp_fn.10:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	call	omp_get_num_threads, 0
	 nop
	mov	%o0, %l2
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %l1
	mov	0, %l0
.LL613:
	smul	%l0, %l2, %g1
	add	%g1, %l1, %g1
	mov	%g1, %g2
	add	%g2, %g2, %g2
	add	%g2, %g1, %g2
	add	%g2, 3, %g1
	cmp	%g1, 0
	ble	.LL610
	 nop
	mov	1, %g1
.LL610:
	cmp	%g2, 0
	bg	.LL611
	 nop
	add	%g2, 7, %g2
	st	%g2, [%fp-8]
	add	%g1, 7, %l3
.LL612:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l3
	bl	.LL612
	 nop
	add	%l0, 1, %l0
	b	.LL613
	 nop
.LL611:
	call	GOMP_barrier, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.10, .-openmp_test_main.omp_fn.10
	.align 4
	.type	openmp_test_main.omp_fn.11, #function
	.proc	020
openmp_test_main.omp_fn.11:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	call	omp_get_num_threads, 0
	 nop
	mov	%o0, %l2
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %l1
	mov	0, %l0
.LL619:
	smul	%l0, %l2, %g1
	add	%g1, %l1, %g1
	mov	%g1, %g2
	add	%g2, %g2, %g2
	add	%g2, %g1, %g2
	add	%g2, 3, %g1
	cmp	%g1, 0
	ble	.LL616
	 nop
	mov	0, %g1
.LL616:
	cmp	%g2, 0
	bge	.LL617
	 nop
	add	%g2, 8, %g2
	st	%g2, [%fp-8]
	add	%g1, 8, %l3
.LL618:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l3
	bl	.LL618
	 nop
	add	%l0, 1, %l0
	b	.LL619
	 nop
.LL617:
	call	GOMP_barrier, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.11, .-openmp_test_main.omp_fn.11
	.align 4
	.type	openmp_test_main.omp_fn.12, #function
	.proc	020
openmp_test_main.omp_fn.12:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL622
	 nop
.LL624:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL623:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL623
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL624
	 nop
.LL622:
	call	GOMP_loop_end_nowait, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.12, .-openmp_test_main.omp_fn.12
	.align 4
	.type	openmp_test_main.omp_fn.13, #function
	.proc	020
openmp_test_main.omp_fn.13:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL627
	 nop
.LL629:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL628:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 3, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL628
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL629
	 nop
.LL627:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.13, .-openmp_test_main.omp_fn.13
	.align 4
	.type	openmp_test_main.omp_fn.14, #function
	.proc	020
openmp_test_main.omp_fn.14:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL632
	 nop
.LL634:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL633:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, -2, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bg	.LL633
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL634
	 nop
.LL632:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.14, .-openmp_test_main.omp_fn.14
	.align 4
	.type	openmp_test_main.omp_fn.15, #function
	.proc	020
openmp_test_main.omp_fn.15:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL637
	 nop
.LL639:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL638:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL638
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL639
	 nop
.LL637:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.15, .-openmp_test_main.omp_fn.15
	.align 4
	.type	openmp_test_main.omp_fn.16, #function
	.proc	020
openmp_test_main.omp_fn.16:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL642
	 nop
.LL644:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL643:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL643
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL644
	 nop
.LL642:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.16, .-openmp_test_main.omp_fn.16
	.align 4
	.type	openmp_test_main.omp_fn.17, #function
	.proc	020
openmp_test_main.omp_fn.17:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL647
	 nop
.LL649:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL648:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL648
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL649
	 nop
.LL647:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.17, .-openmp_test_main.omp_fn.17
	.align 4
	.type	openmp_test_main.omp_fn.18, #function
	.proc	020
openmp_test_main.omp_fn.18:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL652
	 nop
.LL654:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL653:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL653
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL654
	 nop
.LL652:
	call	GOMP_loop_end_nowait, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.18, .-openmp_test_main.omp_fn.18
	.align 4
	.type	openmp_test_main.omp_fn.19, #function
	.proc	020
openmp_test_main.omp_fn.19:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL657
	 nop
.LL659:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL658:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 3, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL658
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL659
	 nop
.LL657:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.19, .-openmp_test_main.omp_fn.19
	.align 4
	.type	openmp_test_main.omp_fn.20, #function
	.proc	020
openmp_test_main.omp_fn.20:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL662
	 nop
.LL664:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL663:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, -2, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bg	.LL663
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL664
	 nop
.LL662:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.20, .-openmp_test_main.omp_fn.20
	.align 4
	.type	openmp_test_main.omp_fn.21, #function
	.proc	020
openmp_test_main.omp_fn.21:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL667
	 nop
.LL669:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL668:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL668
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL669
	 nop
.LL667:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.21, .-openmp_test_main.omp_fn.21
	.align 4
	.type	openmp_test_main.omp_fn.22, #function
	.proc	020
openmp_test_main.omp_fn.22:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL672
	 nop
.LL674:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL673:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL673
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL674
	 nop
.LL672:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.22, .-openmp_test_main.omp_fn.22
	.align 4
	.type	openmp_test_main.omp_fn.23, #function
	.proc	020
openmp_test_main.omp_fn.23:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL677
	 nop
.LL679:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL678:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL678
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL679
	 nop
.LL677:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.23, .-openmp_test_main.omp_fn.23
	.align 4
	.type	openmp_test_main.omp_fn.24, #function
	.proc	020
openmp_test_main.omp_fn.24:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL682
	 nop
.LL684:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL683:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL683
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL684
	 nop
.LL682:
	call	GOMP_loop_end_nowait, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.24, .-openmp_test_main.omp_fn.24
	.align 4
	.type	openmp_test_main.omp_fn.25, #function
	.proc	020
openmp_test_main.omp_fn.25:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL687
	 nop
.LL689:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL688:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 3, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL688
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL689
	 nop
.LL687:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.25, .-openmp_test_main.omp_fn.25
	.align 4
	.type	openmp_test_main.omp_fn.26, #function
	.proc	020
openmp_test_main.omp_fn.26:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL692
	 nop
.LL694:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL693:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, -2, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bg	.LL693
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL694
	 nop
.LL692:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.26, .-openmp_test_main.omp_fn.26
	.align 4
	.type	openmp_test_main.omp_fn.27, #function
	.proc	020
openmp_test_main.omp_fn.27:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL697
	 nop
.LL699:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL698:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL698
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL699
	 nop
.LL697:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.27, .-openmp_test_main.omp_fn.27
	.align 4
	.type	openmp_test_main.omp_fn.28, #function
	.proc	020
openmp_test_main.omp_fn.28:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL702
	 nop
.LL704:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL703:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL703
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL704
	 nop
.LL702:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.28, .-openmp_test_main.omp_fn.28
	.align 4
	.type	openmp_test_main.omp_fn.29, #function
	.proc	020
openmp_test_main.omp_fn.29:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL707
	 nop
.LL709:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL708:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL708
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL709
	 nop
.LL707:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.29, .-openmp_test_main.omp_fn.29
	.align 4
	.type	openmp_test_main.omp_fn.30, #function
	.proc	020
openmp_test_main.omp_fn.30:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL712
	 nop
.LL714:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL713:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL713
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL714
	 nop
.LL712:
	call	GOMP_loop_end_nowait, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.30, .-openmp_test_main.omp_fn.30
	.align 4
	.type	openmp_test_main.omp_fn.31, #function
	.proc	020
openmp_test_main.omp_fn.31:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL717
	 nop
.LL719:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL718:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 3, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL718
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL719
	 nop
.LL717:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.31, .-openmp_test_main.omp_fn.31
	.align 4
	.type	openmp_test_main.omp_fn.32, #function
	.proc	020
openmp_test_main.omp_fn.32:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL722
	 nop
.LL724:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL723:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, -2, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bg	.LL723
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL724
	 nop
.LL722:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.32, .-openmp_test_main.omp_fn.32
	.align 4
	.type	openmp_test_main.omp_fn.33, #function
	.proc	020
openmp_test_main.omp_fn.33:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL727
	 nop
.LL729:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL728:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL728
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL729
	 nop
.LL727:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.33, .-openmp_test_main.omp_fn.33
	.align 4
	.type	openmp_test_main.omp_fn.34, #function
	.proc	020
openmp_test_main.omp_fn.34:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL732
	 nop
.LL734:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL733:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL733
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL734
	 nop
.LL732:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.34, .-openmp_test_main.omp_fn.34
	.align 4
	.type	openmp_test_main.omp_fn.35, #function
	.proc	020
openmp_test_main.omp_fn.35:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL737
	 nop
.LL739:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL738:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL738
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL739
	 nop
.LL737:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.35, .-openmp_test_main.omp_fn.35
	.align 4
	.type	openmp_test_main.omp_fn.36, #function
	.proc	020
openmp_test_main.omp_fn.36:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_runtime_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL742
	 nop
.LL744:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL743:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL743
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
	bne	.LL744
	 nop
.LL742:
	call	GOMP_loop_end_nowait, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.36, .-openmp_test_main.omp_fn.36
	.align 4
	.type	openmp_test_main.omp_fn.37, #function
	.proc	020
openmp_test_main.omp_fn.37:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_runtime_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL747
	 nop
.LL749:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL748:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 3, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL748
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
	bne	.LL749
	 nop
.LL747:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.37, .-openmp_test_main.omp_fn.37
	.align 4
	.type	openmp_test_main.omp_fn.38, #function
	.proc	020
openmp_test_main.omp_fn.38:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_runtime_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL752
	 nop
.LL754:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL753:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, -2, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bg	.LL753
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
	bne	.LL754
	 nop
.LL752:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.38, .-openmp_test_main.omp_fn.38
	.align 4
	.type	openmp_test_main.omp_fn.39, #function
	.proc	020
openmp_test_main.omp_fn.39:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_runtime_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL757
	 nop
.LL759:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL758:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL758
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
	bne	.LL759
	 nop
.LL757:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.39, .-openmp_test_main.omp_fn.39
	.align 4
	.type	openmp_test_main.omp_fn.40, #function
	.proc	020
openmp_test_main.omp_fn.40:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_runtime_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL762
	 nop
.LL764:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL763:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL763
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
	bne	.LL764
	 nop
.LL762:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.40, .-openmp_test_main.omp_fn.40
	.align 4
	.type	openmp_test_main.omp_fn.41, #function
	.proc	020
openmp_test_main.omp_fn.41:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_runtime_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL767
	 nop
.LL769:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL768:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL768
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
	bne	.LL769
	 nop
.LL767:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.41, .-openmp_test_main.omp_fn.41
	.align 4
	.type	openmp_test_main.omp_fn.42, #function
	.proc	020
openmp_test_main.omp_fn.42:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_runtime_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL772
	 nop
.LL774:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL773:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL773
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
	bne	.LL774
	 nop
.LL772:
	call	GOMP_loop_end_nowait, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.42, .-openmp_test_main.omp_fn.42
	.align 4
	.type	openmp_test_main.omp_fn.43, #function
	.proc	020
openmp_test_main.omp_fn.43:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_runtime_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL777
	 nop
.LL779:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL778:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 3, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL778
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
	bne	.LL779
	 nop
.LL777:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.43, .-openmp_test_main.omp_fn.43
	.align 4
	.type	openmp_test_main.omp_fn.44, #function
	.proc	020
openmp_test_main.omp_fn.44:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_runtime_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL782
	 nop
.LL784:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL783:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, -2, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bg	.LL783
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
	bne	.LL784
	 nop
.LL782:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.44, .-openmp_test_main.omp_fn.44
	.align 4
	.type	openmp_test_main.omp_fn.45, #function
	.proc	020
openmp_test_main.omp_fn.45:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_runtime_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL787
	 nop
.LL789:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL788:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL788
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
	bne	.LL789
	 nop
.LL787:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.45, .-openmp_test_main.omp_fn.45
	.align 4
	.type	openmp_test_main.omp_fn.46, #function
	.proc	020
openmp_test_main.omp_fn.46:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_runtime_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL792
	 nop
.LL794:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL793:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL793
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
	bne	.LL794
	 nop
.LL792:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.46, .-openmp_test_main.omp_fn.46
	.align 4
	.type	openmp_test_main.omp_fn.47, #function
	.proc	020
openmp_test_main.omp_fn.47:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_runtime_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL797
	 nop
.LL799:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL798:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL798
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
	bne	.LL799
	 nop
.LL797:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.47, .-openmp_test_main.omp_fn.47
	.align 4
	.type	openmp_test_main.omp_fn.48, #function
	.proc	020
openmp_test_main.omp_fn.48:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_runtime_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL802
	 nop
.LL804:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL803:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL803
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
	bne	.LL804
	 nop
.LL802:
	call	GOMP_loop_end_nowait, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.48, .-openmp_test_main.omp_fn.48
	.align 4
	.type	openmp_test_main.omp_fn.49, #function
	.proc	020
openmp_test_main.omp_fn.49:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_runtime_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL807
	 nop
.LL809:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL808:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 3, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL808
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
	bne	.LL809
	 nop
.LL807:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.49, .-openmp_test_main.omp_fn.49
	.align 4
	.type	openmp_test_main.omp_fn.50, #function
	.proc	020
openmp_test_main.omp_fn.50:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_runtime_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL812
	 nop
.LL814:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL813:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, -2, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bg	.LL813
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
	bne	.LL814
	 nop
.LL812:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.50, .-openmp_test_main.omp_fn.50
	.align 4
	.type	openmp_test_main.omp_fn.51, #function
	.proc	020
openmp_test_main.omp_fn.51:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_runtime_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL817
	 nop
.LL819:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL818:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL818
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
	bne	.LL819
	 nop
.LL817:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.51, .-openmp_test_main.omp_fn.51
	.align 4
	.type	openmp_test_main.omp_fn.52, #function
	.proc	020
openmp_test_main.omp_fn.52:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_runtime_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL822
	 nop
.LL824:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL823:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL823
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
	bne	.LL824
	 nop
.LL822:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.52, .-openmp_test_main.omp_fn.52
	.align 4
	.type	openmp_test_main.omp_fn.53, #function
	.proc	020
openmp_test_main.omp_fn.53:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_runtime_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL827
	 nop
.LL829:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL828:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL828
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
	bne	.LL829
	 nop
.LL827:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.53, .-openmp_test_main.omp_fn.53
	.align 4
	.type	openmp_test_main.omp_fn.54, #function
	.proc	020
openmp_test_main.omp_fn.54:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_runtime_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL832
	 nop
.LL834:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL833:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL833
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
	bne	.LL834
	 nop
.LL832:
	call	GOMP_loop_end_nowait, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.54, .-openmp_test_main.omp_fn.54
	.align 4
	.type	openmp_test_main.omp_fn.55, #function
	.proc	020
openmp_test_main.omp_fn.55:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_runtime_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL837
	 nop
.LL839:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL838:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 3, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL838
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
	bne	.LL839
	 nop
.LL837:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.55, .-openmp_test_main.omp_fn.55
	.align 4
	.type	openmp_test_main.omp_fn.56, #function
	.proc	020
openmp_test_main.omp_fn.56:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_runtime_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL842
	 nop
.LL844:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL843:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, -2, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bg	.LL843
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
	bne	.LL844
	 nop
.LL842:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.56, .-openmp_test_main.omp_fn.56
	.align 4
	.type	openmp_test_main.omp_fn.57, #function
	.proc	020
openmp_test_main.omp_fn.57:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_runtime_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL847
	 nop
.LL849:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL848:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL848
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
	bne	.LL849
	 nop
.LL847:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.57, .-openmp_test_main.omp_fn.57
	.align 4
	.type	openmp_test_main.omp_fn.58, #function
	.proc	020
openmp_test_main.omp_fn.58:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_runtime_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL852
	 nop
.LL854:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL853:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL853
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
	bne	.LL854
	 nop
.LL852:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.58, .-openmp_test_main.omp_fn.58
	.align 4
	.type	openmp_test_main.omp_fn.59, #function
	.proc	020
openmp_test_main.omp_fn.59:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_runtime_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL857
	 nop
.LL859:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL858:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL858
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
	bne	.LL859
	 nop
.LL857:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.59, .-openmp_test_main.omp_fn.59
	.align 4
	.type	openmp_test_main.omp_fn.60, #function
	.proc	020
openmp_test_main.omp_fn.60:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL862
	 nop
.LL864:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL863:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL863
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL864
	 nop
.LL862:
	call	GOMP_loop_end_nowait, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.60, .-openmp_test_main.omp_fn.60
	.align 4
	.type	openmp_test_main.omp_fn.61, #function
	.proc	020
openmp_test_main.omp_fn.61:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL867
	 nop
.LL869:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL868:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL868
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL869
	 nop
.LL867:
	call	GOMP_loop_end_nowait, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.61, .-openmp_test_main.omp_fn.61
	.align 4
	.type	openmp_test_main.omp_fn.62, #function
	.proc	020
openmp_test_main.omp_fn.62:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_runtime_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL872
	 nop
.LL874:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL873:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL873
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
	bne	.LL874
	 nop
.LL872:
	call	GOMP_loop_end_nowait, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.62, .-openmp_test_main.omp_fn.62
	.align 4
	.type	openmp_test_main.omp_fn.63, #function
	.proc	020
openmp_test_main.omp_fn.63:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL877
	 nop
.LL879:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL878:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL878
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL879
	 nop
.LL877:
	call	GOMP_loop_end_nowait, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.63, .-openmp_test_main.omp_fn.63
	.align 4
	.type	openmp_test_main.omp_fn.64, #function
	.proc	020
openmp_test_main.omp_fn.64:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL882
	 nop
.LL884:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL883:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL883
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL884
	 nop
.LL882:
	call	GOMP_loop_end_nowait, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.64, .-openmp_test_main.omp_fn.64
	.align 4
	.type	openmp_test_main.omp_fn.65, #function
	.proc	020
openmp_test_main.omp_fn.65:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL887
	 nop
.LL889:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL888:
	call	GOMP_critical_start, 0
	 nop
	ld	[%fp-8], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
	ld	[%fp-4], %g2
	add	%g2, 1, %g3
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g3, [%g2+%g1]
	call	GOMP_critical_end, 0
	 nop
	ld	[%fp-8], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l0
	bl	.LL888
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL889
	 nop
.LL887:
	call	GOMP_loop_end_nowait, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.65, .-openmp_test_main.omp_fn.65
	.align 4
	.type	openmp_test_main.omp_fn.66, #function
	.proc	020
openmp_test_main.omp_fn.66:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	call	omp_get_num_threads, 0
	 nop
	mov	%o0, %l0
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %g3
	mov	10, %g1
	sra	%g1, 31, %g2
	wr	%g2, 0, %y
	nop
	nop
	nop
	sdiv	%g1, %l0, %g1
	smul	%g1, %l0, %g2
	xor	%g2, 10, %g2
	subcc	%g0, %g2, %g0
	addx	%g0, 0, %g2
	add	%g2, %g1, %g2
	smul	%g2, %g3, %g1
	add	%g1, %g2, %g2
	mov	%g2, %l0
	cmp	%l0, 10
	ble	.LL892
	 nop
	mov	10, %l0
.LL892:
	cmp	%g1, %l0
	bge	.LL895
	 nop
	st	%g1, [%fp-4]
.LL894:
	ld	[%fp-4], %l1
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %g3
	sethi	%hi(owner.3216), %g1
	or	%g1, %lo(owner.3216), %g2
	sll	%l1, 2, %g1
	st	%g3, [%g2+%g1]
	ld	[%fp-4], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	cmp	%g1, %l0
	bl	.LL894
	 nop
.LL895:
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.66, .-openmp_test_main.omp_fn.66
	.local	owner.3216
	.common	owner.3216,40,4
	.align 4
	.type	openmp_test_main.omp_fn.67, #function
	.proc	020
openmp_test_main.omp_fn.67:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	call	omp_get_num_threads, 0
	 nop
	mov	%o0, %l3
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %l2
	mov	0, %l0
.LL900:
	smul	%l0, %l3, %g1
	add	%g1, %l2, %g1
	add	%g1, %g1, %g1
	add	%g1, 2, %g2
	mov	%g2, %l1
	cmp	%l1, 10
	ble	.LL897
	 nop
	mov	10, %l1
.LL897:
	cmp	%g1, 10
	bge	.LL901
	 nop
	st	%g1, [%fp-4]
.LL899:
	ld	[%fp-4], %l4
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %g3
	sethi	%hi(owner.3216), %g1
	or	%g1, %lo(owner.3216), %g2
	sll	%l4, 2, %g1
	st	%g3, [%g2+%g1]
	ld	[%fp-4], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	cmp	%g1, %l1
	bl	.LL899
	 nop
	add	%l0, 1, %l0
	b	.LL900
	 nop
.LL901:
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.67, .-openmp_test_main.omp_fn.67
	.align 4
	.type	openmp_test_main.omp_fn.68, #function
	.proc	020
openmp_test_main.omp_fn.68:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	st	%g0, [%fp-16]
	add	%fp, -12, %g2
	add	%fp, -8, %g1
	mov	1, %o0
	mov	101, %o1
	mov	1, %o2
	mov	3, %o3
	mov	%g2, %o4
	mov	%g1, %o5
	call	GOMP_loop_dynamic_start, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL903
	 nop
.LL905:
	ld	[%fp-12], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
.LL904:
	ld	[%fp-16], %g3
	ld	[%fp-4], %g2
	add	%g3, %g2, %g2
	st	%g2, [%fp-16]
	ld	[%fp-4], %g2
	add	%g2, 1, %g2
	st	%g2, [%fp-4]
	ld	[%fp-4], %g2
	cmp	%g2, %g1
	bl	.LL904
	 nop
	add	%fp, -12, %g2
	add	%fp, -8, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL905
	 nop
.LL903:
	call	GOMP_loop_end_nowait, 0
	 nop
	ld	[%fp+68], %l0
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
	.size	openmp_test_main.omp_fn.68, .-openmp_test_main.omp_fn.68
	.align 4
	.type	openmp_test_main.omp_fn.69, #function
	.proc	020
openmp_test_main.omp_fn.69:
	save	%sp, -160, %sp
	st	%i0, [%fp+68]
	ld	[%fp+68], %g1
	ld	[%g1], %g2
	ld	[%fp+68], %g1
	ld	[%g1+4], %g1
	mov	%g2, %l0
	mov	%g1, %l2
	call	omp_get_num_threads, 0
	 nop
	mov	%o0, %l1
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %g3
	sub	%l2, %l0, %g2
	sra	%g2, 31, %g4
	wr	%g4, 0, %y
	nop
	nop
	nop
	sdiv	%g2, %l1, %g1
	smul	%g1, %l1, %g4
	xor	%g4, %g2, %g4
	subcc	%g0, %g4, %g0
	addx	%g0, 0, %g4
	add	%g4, %g1, %g1
	smul	%g1, %g3, %g3
	add	%g3, %g1, %g1
	cmp	%g1, %g2
	ble	.LL908
	 nop
	mov	%g2, %g1
.LL908:
	cmp	%g3, %g1
	bge	.LL909
	 nop
	add	%g3, %l0, %g2
	st	%g2, [%fp-60]
	add	%g1, %l0, %g1
.LL910:
	ld	[%fp+68], %g2
	mov	1, %g3
	st	%g3, [%g2+8]
	ld	[%fp-60], %g2
	add	%g2, 1, %g2
	st	%g2, [%fp-60]
	ld	[%fp-60], %g2
	cmp	%g2, %g1
	bl	.LL910
	 nop
.LL909:
	call	GOMP_barrier, 0
	 nop
	ld	[%fp+68], %g1
	ld	[%g1], %g2
	ld	[%fp+68], %g1
	ld	[%g1+4], %g1
	mov	%g2, %l0
	mov	%g1, %l2
	call	omp_get_num_threads, 0
	 nop
	mov	%o0, %l1
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %o5
	sub	%l2, %l0, %g2
	mov	0, %g1
.LL914:
	smul	%g1, %l1, %g3
	add	%g3, %o5, %g3
	add	%g3, %g3, %g3
	mov	%g3, %g4
	add	%g4, 2, %g3
	cmp	%g3, %g2
	ble	.LL911
	 nop
	mov	%g2, %g3
.LL911:
	cmp	%g4, %g2
	bge	.LL912
	 nop
	add	%g4, %l0, %g4
	st	%g4, [%fp-56]
	add	%g3, %l0, %g3
.LL913:
	ld	[%fp+68], %g4
	mov	1, %o4
	st	%o4, [%g4+8]
	ld	[%fp-56], %g4
	add	%g4, 1, %g4
	st	%g4, [%fp-56]
	ld	[%fp-56], %g4
	cmp	%g4, %g3
	bl	.LL913
	 nop
	add	%g1, 1, %g1
	b	.LL914
	 nop
.LL912:
	call	GOMP_barrier, 0
	 nop
	ld	[%fp+68], %g1
	ld	[%g1], %g2
	ld	[%fp+68], %g1
	ld	[%g1+4], %g1
	mov	%g2, %g4
	mov	%g1, %g3
	add	%fp, -52, %g2
	add	%fp, -48, %g1
	mov	%g4, %o0
	mov	%g3, %o1
	mov	1, %o2
	mov	1, %o3
	mov	%g2, %o4
	mov	%g1, %o5
	call	GOMP_loop_dynamic_start, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL915
	 nop
.LL917:
	ld	[%fp-52], %g1
	st	%g1, [%fp-44]
	ld	[%fp-48], %g1
.LL916:
	ld	[%fp+68], %g2
	mov	1, %g3
	st	%g3, [%g2+8]
	ld	[%fp-44], %g2
	add	%g2, 1, %g2
	st	%g2, [%fp-44]
	ld	[%fp-44], %g2
	cmp	%g2, %g1
	bl	.LL916
	 nop
	add	%fp, -52, %g2
	add	%fp, -48, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL917
	 nop
.LL915:
	call	GOMP_loop_end, 0
	 nop
	ld	[%fp+68], %g1
	ld	[%g1], %g2
	ld	[%fp+68], %g1
	ld	[%g1+4], %g1
	mov	%g2, %g4
	mov	%g1, %g3
	add	%fp, -40, %g2
	add	%fp, -36, %g1
	mov	%g4, %o0
	mov	%g3, %o1
	mov	1, %o2
	mov	1, %o3
	mov	%g2, %o4
	mov	%g1, %o5
	call	GOMP_loop_guided_start, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL918
	 nop
.LL920:
	ld	[%fp-40], %g1
	st	%g1, [%fp-32]
	ld	[%fp-36], %g1
.LL919:
	ld	[%fp+68], %g2
	mov	1, %g3
	st	%g3, [%g2+8]
	ld	[%fp-32], %g2
	add	%g2, 1, %g2
	st	%g2, [%fp-32]
	ld	[%fp-32], %g2
	cmp	%g2, %g1
	bl	.LL919
	 nop
	add	%fp, -40, %g2
	add	%fp, -36, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL920
	 nop
.LL918:
	call	GOMP_loop_end, 0
	 nop
	ld	[%fp+68], %g1
	ld	[%g1+4], %g2
	ld	[%fp+68], %g1
	ld	[%g1], %g1
	mov	%g2, %l0
	mov	%g1, %l2
	call	omp_get_num_threads, 0
	 nop
	mov	%o0, %l1
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %o5
	sub	%l0, %l2, %g2
	mov	0, %g1
.LL924:
	smul	%g1, %l1, %g3
	add	%g3, %o5, %g3
	add	%g3, %g3, %g3
	mov	%g3, %g4
	add	%g4, 2, %g3
	cmp	%g3, %g2
	ble	.LL921
	 nop
	mov	%g2, %g3
.LL921:
	cmp	%g4, %g2
	bge	.LL922
	 nop
	sub	%l0, %g4, %g4
	st	%g4, [%fp-28]
	sub	%l0, %g3, %g3
.LL923:
	ld	[%fp+68], %g4
	mov	1, %o4
	st	%o4, [%g4+8]
	ld	[%fp-28], %g4
	add	%g4, -1, %g4
	st	%g4, [%fp-28]
	ld	[%fp-28], %g4
	cmp	%g4, %g3
	bg	.LL923
	 nop
	add	%g1, 1, %g1
	b	.LL924
	 nop
.LL922:
	call	GOMP_barrier, 0
	 nop
	ld	[%fp+68], %g1
	ld	[%g1+4], %g2
	ld	[%fp+68], %g1
	ld	[%g1], %g1
	mov	%g2, %g4
	mov	%g1, %g3
	add	%fp, -24, %g2
	add	%fp, -20, %g1
	mov	%g4, %o0
	mov	%g3, %o1
	mov	-1, %o2
	mov	1, %o3
	mov	%g2, %o4
	mov	%g1, %o5
	call	GOMP_loop_dynamic_start, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL925
	 nop
.LL927:
	ld	[%fp-24], %g1
	st	%g1, [%fp-16]
	ld	[%fp-20], %g1
.LL926:
	ld	[%fp+68], %g2
	mov	1, %g3
	st	%g3, [%g2+8]
	ld	[%fp-16], %g2
	add	%g2, -1, %g2
	st	%g2, [%fp-16]
	ld	[%fp-16], %g2
	cmp	%g2, %g1
	bg	.LL926
	 nop
	add	%fp, -24, %g2
	add	%fp, -20, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL927
	 nop
.LL925:
	call	GOMP_loop_end, 0
	 nop
	ld	[%fp+68], %g1
	ld	[%g1], %g2
	ld	[%fp+68], %g1
	ld	[%g1], %g1
	mov	%g2, %g4
	mov	%g1, %g3
	add	%fp, -12, %g2
	add	%fp, -8, %g1
	mov	%g4, %o0
	mov	%g3, %o1
	mov	1, %o2
	mov	1, %o3
	mov	%g2, %o4
	mov	%g1, %o5
	call	GOMP_loop_dynamic_start, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL928
	 nop
.LL930:
	ld	[%fp-12], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
.LL929:
	ld	[%fp+68], %g2
	mov	1, %g3
	st	%g3, [%g2+8]
	ld	[%fp-4], %g2
	add	%g2, 1, %g2
	st	%g2, [%fp-4]
	ld	[%fp-4], %g2
	cmp	%g2, %g1
	bl	.LL929
	 nop
	add	%fp, -12, %g2
	add	%fp, -8, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL930
	 nop
.LL928:
	call	GOMP_loop_end, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.69, .-openmp_test_main.omp_fn.69
	.align 4
	.type	openmp_test_main.omp_fn.70, #function
	.proc	020
openmp_test_main.omp_fn.70:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -12, %g2
	add	%fp, -8, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL933
	 nop
.LL936:
	ld	[%fp-12], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %l0
.LL935:
	ld	[%fp-4], %g1
	cmp	%g1, 0
	be	.LL934
	 nop
.LL937:
	ld	[%fp-4], %l1
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %g3
	sethi	%hi(owner.3230), %g1
	or	%g1, %lo(owner.3230), %g2
	sll	%l1, 2, %g1
	st	%g3, [%g2+%g1]
	ld	[%fp-4], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	cmp	%g1, %l0
	bl	.LL935
	 nop
	add	%fp, -12, %g2
	add	%fp, -8, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL936
	 nop
	b	.LL933
	 nop
.LL934:
	st	%g0, [%fp-16]
.LL938:
	ld	[%fp-16], %g1
	cmp	%g1, 499
	bg	.LL937
	 nop
	ld	[%fp-16], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-16]
	b	.LL938
	 nop
.LL933:
	call	GOMP_loop_end_nowait, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.70, .-openmp_test_main.omp_fn.70
	.local	owner.3230
	.common	owner.3230,160,4
	.align 4
	.type	openmp_test_main.omp_fn.71, #function
	.proc	020
openmp_test_main.omp_fn.71:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	0, %o0
	mov	30, %o1
	mov	1, %o2
	mov	0, %o3
	mov	%g2, %o4
	mov	%g1, %o5
	call	GOMP_loop_static_start, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL941
	 nop
.LL943:
	ld	[%fp-16], %g1
	ld	[%fp-12], %o5
	mov	%g1, %g2
	sra	%g2, 31, %g3
	wr	%g3, 0, %y
	nop
	nop
	nop
	sdiv	%g2, 5, %g4
	mov	%g4, %g3
	sll	%g3, 2, %g3
	add	%g3, %g4, %g3
	sub	%g2, %g3, %g3
	st	%g3, [%fp-8]
	sra	%g2, 31, %g4
	wr	%g4, 0, %y
	nop
	nop
	nop
	sdiv	%g2, 5, %g3
	sra	%g3, 31, %g2
	wr	%g2, 0, %y
	nop
	nop
	nop
	sdiv	%g3, 6, %g4
	mov	%g4, %g2
	add	%g2, %g2, %g2
	add	%g2, %g4, %g2
	add	%g2, %g2, %g2
	sub	%g3, %g2, %g2
	st	%g2, [%fp-4]
.LL944:
	ld	[%fp-4], %g3
	ld	[%fp-8], %o4
	sethi	%hi(cell.3239), %g2
	or	%g2, %lo(cell.3239), %g4
	mov	%g3, %g2
	sll	%g2, 2, %g2
	add	%g2, %g3, %g2
	add	%g2, %o4, %g2
	sll	%g2, 2, %g2
	mov	1, %g3
	st	%g3, [%g4+%g2]
	add	%g1, 1, %g1
	cmp	%g1, %o5
	bl	.LL942
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_static_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL943
	 nop
	b	.LL941
	 nop
.LL942:
	ld	[%fp-8], %g2
	add	%g2, 1, %g2
	st	%g2, [%fp-8]
	ld	[%fp-8], %g2
	cmp	%g2, 4
	ble	.LL944
	 nop
	st	%g0, [%fp-8]
	ld	[%fp-4], %g2
	add	%g2, 1, %g2
	st	%g2, [%fp-4]
	b	.LL944
	 nop
.LL941:
	call	GOMP_loop_end_nowait, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.71, .-openmp_test_main.omp_fn.71
	.local	cell.3239
	.common	cell.3239,120,4
	.align 4
	.type	openmp_test_main.omp_fn.72, #function
	.proc	020
openmp_test_main.omp_fn.72:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL947
	 nop
.LL949:
	ld	[%fp-16], %g1
	ld	[%fp-12], %o5
	mov	%g1, %g2
	sra	%g2, 31, %g3
	wr	%g3, 0, %y
	nop
	nop
	nop
	sdiv	%g2, 5, %g4
	mov	%g4, %g3
	sll	%g3, 2, %g3
	add	%g3, %g4, %g3
	sub	%g2, %g3, %g3
	st	%g3, [%fp-8]
	sra	%g2, 31, %g4
	wr	%g4, 0, %y
	nop
	nop
	nop
	sdiv	%g2, 5, %g3
	sra	%g3, 31, %g2
	wr	%g2, 0, %y
	nop
	nop
	nop
	sdiv	%g3, 6, %g4
	mov	%g4, %g2
	add	%g2, %g2, %g2
	add	%g2, %g4, %g2
	add	%g2, %g2, %g2
	sub	%g3, %g2, %g2
	st	%g2, [%fp-4]
.LL950:
	ld	[%fp-4], %g3
	ld	[%fp-8], %o3
	ld	[%fp-4], %g4
	ld	[%fp-8], %o2
	sethi	%hi(cell.3239), %g2
	or	%g2, %lo(cell.3239), %o4
	mov	%g4, %g2
	sll	%g2, 2, %g2
	add	%g2, %g4, %g2
	add	%g2, %o2, %g2
	sll	%g2, 2, %g2
	ld	[%o4+%g2], %g2
	add	%g2, 1, %o4
	sethi	%hi(cell.3239), %g2
	or	%g2, %lo(cell.3239), %g4
	mov	%g3, %g2
	sll	%g2, 2, %g2
	add	%g2, %g3, %g2
	add	%g2, %o3, %g2
	sll	%g2, 2, %g2
	st	%o4, [%g4+%g2]
	add	%g1, 1, %g1
	cmp	%g1, %o5
	bl	.LL948
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_dynamic_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL949
	 nop
	b	.LL947
	 nop
.LL948:
	ld	[%fp-8], %g2
	add	%g2, 1, %g2
	st	%g2, [%fp-8]
	ld	[%fp-8], %g2
	cmp	%g2, 4
	ble	.LL950
	 nop
	st	%g0, [%fp-8]
	ld	[%fp-4], %g2
	add	%g2, 1, %g2
	st	%g2, [%fp-4]
	b	.LL950
	 nop
.LL947:
	call	GOMP_loop_end_nowait, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.72, .-openmp_test_main.omp_fn.72
	.align 4
	.type	openmp_test_main.omp_fn.73, #function
	.proc	020
openmp_test_main.omp_fn.73:
	save	%sp, -112, %sp
	st	%i0, [%fp+68]
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	be	.LL953
	 nop
.LL955:
	ld	[%fp-16], %g1
	ld	[%fp-12], %o5
	mov	%g1, %g2
	sra	%g2, 31, %g3
	wr	%g3, 0, %y
	nop
	nop
	nop
	sdiv	%g2, 5, %g4
	mov	%g4, %g3
	sll	%g3, 2, %g3
	add	%g3, %g4, %g3
	sub	%g2, %g3, %g3
	st	%g3, [%fp-8]
	sra	%g2, 31, %g4
	wr	%g4, 0, %y
	nop
	nop
	nop
	sdiv	%g2, 5, %g3
	sra	%g3, 31, %g2
	wr	%g2, 0, %y
	nop
	nop
	nop
	sdiv	%g3, 6, %g4
	mov	%g4, %g2
	add	%g2, %g2, %g2
	add	%g2, %g4, %g2
	add	%g2, %g2, %g2
	sub	%g3, %g2, %g2
	st	%g2, [%fp-4]
.LL956:
	ld	[%fp-4], %g3
	ld	[%fp-8], %o3
	ld	[%fp-4], %g4
	ld	[%fp-8], %o2
	sethi	%hi(cell.3239), %g2
	or	%g2, %lo(cell.3239), %o4
	mov	%g4, %g2
	sll	%g2, 2, %g2
	add	%g2, %g4, %g2
	add	%g2, %o2, %g2
	sll	%g2, 2, %g2
	ld	[%o4+%g2], %g2
	add	%g2, 1, %o4
	sethi	%hi(cell.3239), %g2
	or	%g2, %lo(cell.3239), %g4
	mov	%g3, %g2
	sll	%g2, 2, %g2
	add	%g2, %g3, %g2
	add	%g2, %o3, %g2
	sll	%g2, 2, %g2
	st	%o4, [%g4+%g2]
	add	%g1, 1, %g1
	cmp	%g1, %o5
	bl	.LL954
	 nop
	add	%fp, -16, %g2
	add	%fp, -12, %g1
	mov	%g2, %o0
	mov	%g1, %o1
	call	GOMP_loop_guided_next, 0
	 nop
	mov	%o0, %g1
	and	%g1, 0xff, %g1
	cmp	%g1, 0
	bne	.LL955
	 nop
	b	.LL953
	 nop
.LL954:
	ld	[%fp-8], %g2
	add	%g2, 1, %g2
	st	%g2, [%fp-8]
	ld	[%fp-8], %g2
	cmp	%g2, 4
	ble	.LL956
	 nop
	st	%g0, [%fp-8]
	ld	[%fp-4], %g2
	add	%g2, 1, %g2
	st	%g2, [%fp-4]
	b	.LL956
	 nop
.LL953:
	call	GOMP_loop_end_nowait, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.73, .-openmp_test_main.omp_fn.73
	.align 4
	.type	start_mmu_on_every_core.omp_fn.74, #function
	.proc	020
start_mmu_on_every_core.omp_fn.74:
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
! 96 "validation/multicore/openmp_mmu/loop_schedules/../../../sparc_core/c/mmu/mmu_common.h" 1
	sta %g1, [%g2] 0x04
! 0 "" 2
	ld	[%fp+68], %g1
	ld	[%g1], %g1
	cmp	%g1, 0
	bne	.LL959
	 nop
	b	.LL967
	 nop
.LL965:
	st	%g1, [%fp-20]
	mov	512, %g1
	st	%g1, [%fp-24]
	ld	[%fp-20], %g1
	ld	[%fp-24], %g2
! 96 "validation/multicore/openmp_mmu/loop_schedules/../../../sparc_core/c/mmu/mmu_common.h" 1
	sta %g1, [%g2] 0x04
! 0 "" 2
	mov	1, %g1
	st	%g1, [%fp-12]
	st	%g0, [%fp-16]
	ld	[%fp-12], %g1
	ld	[%fp-16], %g2
! 96 "validation/multicore/openmp_mmu/loop_schedules/../../../sparc_core/c/mmu/mmu_common.h" 1
	sta %g1, [%g2] 0x04
! 0 "" 2
	st	%g0, [%fp-8]
	ld	[%fp-8], %g1
! 90 "validation/multicore/openmp_mmu/loop_schedules/../../../sparc_core/c/mmu/mmu_common.h" 1
	lda [%g1] 0x04, %g1
! 0 "" 2
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	and	%g1, 1, %g1
	cmp	%g1, 0
	be	.LL961
	 nop
.LL964:
	ld	[%fp+68], %g1
	ld	[%g1+4], %g1
	cmp	%g1, 0
	be	.LL966
	 nop
.LL962:
	call	tlb_shootdown_start_on_this_core, 0
	 nop
	b	.LL966
	 nop
.LL961:
	ld	[%fp+68], %g1
	st	%g0, [%g1+8]
	b	.LL964
	 nop
.LL967:
	mov	0, %g1
	b	.LL965
	 nop
.LL959:
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %g1
	sll	%g1, 2, %g1
	ld	[%fp+68], %g2
	ld	[%g2], %g2
	add	%g2, %g1, %g1
	ld	[%g1], %g1
	b	.LL965
	 nop
.LL966:
	restore
	jmp	%o7+8
	 nop
	.size	start_mmu_on_every_core.omp_fn.74, .-start_mmu_on_every_core.omp_fn.74
	.ident	"GCC: (GNU) 4.4.3"
