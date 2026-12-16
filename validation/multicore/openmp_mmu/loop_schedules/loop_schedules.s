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
	be	.LL388
	 nop
	ld	[%fp-12], %g1
	srl	%g1, 24, %g2
	ld	[%fp+68], %g1
	st	%g2, [%g1]
.LL388:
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
	.align 4
	.type	tlb_shootdown_start_on_this_core, #function
	.proc	020
tlb_shootdown_start_on_this_core:
	save	%sp, -96, %sp
	sethi	%hi(tlb_shootdown_ipi_handler), %g1
	or	%g1, %lo(tlb_shootdown_ipi_handler), %o0
	call	ipi_start_on_this_core, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	tlb_shootdown_start_on_this_core, .-tlb_shootdown_start_on_this_core
	.align 4
	.type	report, #function
	.proc	020
report:
	save	%sp, -104, %sp
	st	%i0, [%fp+68]
	st	%i1, [%fp+72]
	ld	[%fp+72], %g1
	cmp	%g1, 31
	bgu	.LL401
	 nop
	ld	[%fp+72], %g1
	mov	1, %g2
	sll	%g2, %g1, %g1
	add	%g1, -1, %g1
	b	.LL402
	 nop
.LL401:
	mov	-1, %g1
.LL402:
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
	b	.LL405
	 nop
.LL406:
	ld	[%fp-36], %g1
	sll	%g1, 2, %g1
	ld	[%fp-40], %g2
	add	%g2, %g1, %g1
	st	%g0, [%g1]
	ld	[%fp-36], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-36]
.LL405:
	ld	[%fp-36], %g1
	cmp	%g1, 255
	ble	.LL406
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
	be	.LL407
	 nop
	mov	128, %g1
	b	.LL408
	 nop
.LL407:
	mov	0, %g1
.LL408:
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
	be	.LL409
	 nop
	mov	128, %g1
	b	.LL410
	 nop
.LL409:
	mov	0, %g1
.LL410:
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
	be	.LL413
	 nop
	mov	128, %g1
	b	.LL414
	 nop
.LL413:
	mov	0, %g1
.LL414:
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
	be	.LL417
	 nop
	mov	128, %g1
	b	.LL418
	 nop
.LL417:
	mov	0, %g1
.LL418:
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
	bne	.LL423
	 nop
	mov	0, %o0
	call	build_context, 0
	 nop
.LL423:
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
	bne	.LL425
	 nop
	sethi	%hi(-1160730624), %g1
	or	%g1, 513, %o0
	mov	0, %o1
	call	omp_end_program, 0
	 nop
.LL425:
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
	b	.LL427
	 nop
.LL428:
	ld	[%fp-4], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	st	%g0, [%g2+%g1]
	ld	[%fp-4], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-4]
.LL427:
	ld	[%fp-4], %g1
	cmp	%g1, 64
	ble	.LL428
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
	b	.LL431
	 nop
.LL435:
	st	%g0, [%fp-4]
	ld	[%fp+76], %g1
	cmp	%g1, 0
	ble	.LL432
	 nop
	ld	[%fp-12], %g2
	ld	[%fp+68], %g1
	cmp	%g2, %g1
	bl	.LL432
	 nop
	ld	[%fp-12], %g2
	ld	[%fp+72], %g1
	cmp	%g2, %g1
	bge	.LL432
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
	bne	.LL432
	 nop
	mov	1, %g1
	st	%g1, [%fp-4]
.LL432:
	ld	[%fp+76], %g1
	cmp	%g1, 0
	bge	.LL433
	 nop
	ld	[%fp-12], %g2
	ld	[%fp+68], %g1
	cmp	%g2, %g1
	bg	.LL433
	 nop
	ld	[%fp-12], %g2
	ld	[%fp+72], %g1
	cmp	%g2, %g1
	ble	.LL433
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
	bne	.LL433
	 nop
	mov	1, %g1
	st	%g1, [%fp-4]
.LL433:
	ld	[%fp-12], %g1
	sethi	%hi(count), %g2
	or	%g2, %lo(count), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g2
	ld	[%fp-4], %g1
	cmp	%g2, %g1
	be	.LL434
	 nop
	st	%g0, [%fp-8]
.LL434:
	ld	[%fp-12], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-12]
.LL431:
	ld	[%fp-12], %g1
	cmp	%g1, 64
	ble	.LL435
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
	bne	.LL438
	 nop
	st	%g0, [%fp-1180]
.LL438:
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
	bne	.LL439
	 nop
	st	%g0, [%fp-1180]
.LL439:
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
	bne	.LL440
	 nop
	st	%g0, [%fp-1180]
.LL440:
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
	bne	.LL441
	 nop
	st	%g0, [%fp-1180]
.LL441:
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
	bne	.LL442
	 nop
	st	%g0, [%fp-1180]
.LL442:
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
	bne	.LL443
	 nop
	st	%g0, [%fp-1180]
.LL443:
	ld	[%fp-1180], %g1
	cmp	%g1, 0
	be	.LL444
	 nop
	ld	[%fp-1184], %g1
	or	%g1, 1, %g1
	st	%g1, [%fp-1184]
.LL444:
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
	bne	.LL445
	 nop
	st	%g0, [%fp-1180]
.LL445:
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
	bne	.LL446
	 nop
	st	%g0, [%fp-1180]
.LL446:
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
	bne	.LL447
	 nop
	st	%g0, [%fp-1180]
.LL447:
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
	bne	.LL448
	 nop
	st	%g0, [%fp-1180]
.LL448:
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
	bne	.LL449
	 nop
	st	%g0, [%fp-1180]
.LL449:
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
	bne	.LL450
	 nop
	st	%g0, [%fp-1180]
.LL450:
	ld	[%fp-1180], %g1
	cmp	%g1, 0
	be	.LL451
	 nop
	ld	[%fp-1184], %g1
	or	%g1, 2, %g1
	st	%g1, [%fp-1184]
.LL451:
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
	bne	.LL452
	 nop
	st	%g0, [%fp-1180]
.LL452:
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
	bne	.LL453
	 nop
	st	%g0, [%fp-1180]
.LL453:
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
	bne	.LL454
	 nop
	st	%g0, [%fp-1180]
.LL454:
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
	bne	.LL455
	 nop
	st	%g0, [%fp-1180]
.LL455:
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
	bne	.LL456
	 nop
	st	%g0, [%fp-1180]
.LL456:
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
	bne	.LL457
	 nop
	st	%g0, [%fp-1180]
.LL457:
	ld	[%fp-1180], %g1
	cmp	%g1, 0
	be	.LL458
	 nop
	ld	[%fp-1184], %g1
	or	%g1, 4, %g1
	st	%g1, [%fp-1184]
.LL458:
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
	bne	.LL459
	 nop
	st	%g0, [%fp-1180]
.LL459:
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
	bne	.LL460
	 nop
	st	%g0, [%fp-1180]
.LL460:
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
	bne	.LL461
	 nop
	st	%g0, [%fp-1180]
.LL461:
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
	bne	.LL462
	 nop
	st	%g0, [%fp-1180]
.LL462:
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
	bne	.LL463
	 nop
	st	%g0, [%fp-1180]
.LL463:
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
	bne	.LL464
	 nop
	st	%g0, [%fp-1180]
.LL464:
	ld	[%fp-1180], %g1
	cmp	%g1, 0
	be	.LL465
	 nop
	ld	[%fp-1184], %g1
	or	%g1, 8, %g1
	st	%g1, [%fp-1184]
.LL465:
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
	bne	.LL466
	 nop
	st	%g0, [%fp-1180]
.LL466:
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
	bne	.LL467
	 nop
	st	%g0, [%fp-1180]
.LL467:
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
	bne	.LL468
	 nop
	st	%g0, [%fp-1180]
.LL468:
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
	bne	.LL469
	 nop
	st	%g0, [%fp-1180]
.LL469:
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
	bne	.LL470
	 nop
	st	%g0, [%fp-1180]
.LL470:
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
	bne	.LL471
	 nop
	st	%g0, [%fp-1180]
.LL471:
	ld	[%fp-1180], %g1
	cmp	%g1, 0
	be	.LL472
	 nop
	ld	[%fp-1184], %g1
	or	%g1, 16, %g1
	st	%g1, [%fp-1184]
.LL472:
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
	bne	.LL473
	 nop
	st	%g0, [%fp-1180]
.LL473:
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
	bne	.LL474
	 nop
	st	%g0, [%fp-1180]
.LL474:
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
	bne	.LL475
	 nop
	st	%g0, [%fp-1180]
.LL475:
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
	bne	.LL476
	 nop
	st	%g0, [%fp-1180]
.LL476:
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
	bne	.LL477
	 nop
	st	%g0, [%fp-1180]
.LL477:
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
	bne	.LL478
	 nop
	st	%g0, [%fp-1180]
.LL478:
	ld	[%fp-1180], %g1
	cmp	%g1, 0
	be	.LL479
	 nop
	ld	[%fp-1184], %g1
	or	%g1, 32, %g1
	st	%g1, [%fp-1184]
.LL479:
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
	bne	.LL480
	 nop
	ld	[%fp-1208], %g1
	cmp	%g1, 4
	be	.LL481
	 nop
.LL480:
	st	%g0, [%fp-860]
.LL481:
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
	bne	.LL482
	 nop
	st	%g0, [%fp-1180]
.LL482:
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
	bne	.LL483
	 nop
	st	%g0, [%fp-1180]
.LL483:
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
	bne	.LL484
	 nop
	st	%g0, [%fp-1180]
.LL484:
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
	bne	.LL485
	 nop
	st	%g0, [%fp-1180]
.LL485:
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
	bne	.LL486
	 nop
	st	%g0, [%fp-1180]
.LL486:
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
	bne	.LL487
	 nop
	st	%g0, [%fp-1180]
.LL487:
	ld	[%fp-1180], %g1
	cmp	%g1, 0
	bne	.LL488
	 nop
	st	%g0, [%fp-860]
.LL488:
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
	bne	.LL489
	 nop
	st	%g0, [%fp-1180]
.LL489:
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
	bne	.LL490
	 nop
	st	%g0, [%fp-1180]
.LL490:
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
	bne	.LL491
	 nop
	st	%g0, [%fp-1180]
.LL491:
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
	bne	.LL492
	 nop
	st	%g0, [%fp-1180]
.LL492:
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
	bne	.LL493
	 nop
	st	%g0, [%fp-1180]
.LL493:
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
	bne	.LL494
	 nop
	st	%g0, [%fp-1180]
.LL494:
	ld	[%fp-1180], %g1
	cmp	%g1, 0
	bne	.LL495
	 nop
	st	%g0, [%fp-860]
.LL495:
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
	bne	.LL496
	 nop
	st	%g0, [%fp-1180]
.LL496:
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
	bne	.LL497
	 nop
	st	%g0, [%fp-1180]
.LL497:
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
	bne	.LL498
	 nop
	st	%g0, [%fp-1180]
.LL498:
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
	bne	.LL499
	 nop
	st	%g0, [%fp-1180]
.LL499:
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
	bne	.LL500
	 nop
	st	%g0, [%fp-1180]
.LL500:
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
	bne	.LL501
	 nop
	st	%g0, [%fp-1180]
.LL501:
	ld	[%fp-1180], %g1
	cmp	%g1, 0
	bne	.LL502
	 nop
	st	%g0, [%fp-860]
.LL502:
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
	bne	.LL503
	 nop
	st	%g0, [%fp-1180]
.LL503:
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
	bne	.LL504
	 nop
	st	%g0, [%fp-1180]
.LL504:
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
	bne	.LL505
	 nop
	st	%g0, [%fp-1180]
.LL505:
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
	bne	.LL506
	 nop
	st	%g0, [%fp-1180]
.LL506:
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
	bne	.LL507
	 nop
	st	%g0, [%fp-1180]
.LL507:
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
	bne	.LL508
	 nop
	st	%g0, [%fp-1180]
.LL508:
	ld	[%fp-1180], %g1
	cmp	%g1, 0
	bne	.LL509
	 nop
	st	%g0, [%fp-860]
.LL509:
	ld	[%fp-860], %g1
	cmp	%g1, 0
	be	.LL510
	 nop
	ld	[%fp-1184], %g1
	or	%g1, 64, %g1
	st	%g1, [%fp-1184]
.LL510:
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
	bne	.LL511
	 nop
	st	%g0, [%fp-648]
.LL511:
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
	bne	.LL512
	 nop
	st	%g0, [%fp-648]
.LL512:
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
	bne	.LL513
	 nop
	st	%g0, [%fp-648]
.LL513:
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
	bne	.LL514
	 nop
	st	%g0, [%fp-648]
.LL514:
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
	bne	.LL515
	 nop
	st	%g0, [%fp-648]
.LL515:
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
	bne	.LL516
	 nop
	st	%g0, [%fp-648]
.LL516:
	ld	[%fp-648], %g1
	cmp	%g1, 0
	be	.LL517
	 nop
	ld	[%fp-1184], %g1
	or	%g1, 128, %g1
	st	%g1, [%fp-1184]
.LL517:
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
	sethi	%hi(owner.3177), %g1
	or	%g1, %lo(owner.3177), %g1
	ld	[%g1], %g1
	cmp	%g1, 0
	be	.LL518
	 nop
	st	%g0, [%fp-596]
.LL518:
	st	%g0, [%fp-1176]
	b	.LL519
	 nop
.LL524:
	ld	[%fp-1176], %g1
	sethi	%hi(owner.3177), %g2
	or	%g2, %lo(owner.3177), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g2
	ld	[%fp-584], %g1
	cmp	%g2, %g1
	bne	.LL520
	 nop
	ld	[%fp-588], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-588]
	b	.LL521
	 nop
.LL520:
	ld	[%fp-1176], %g1
	sethi	%hi(owner.3177), %g2
	or	%g2, %lo(owner.3177), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g2
	ld	[%fp-584], %g1
	add	%g1, 1, %g1
	cmp	%g2, %g1
	be	.LL522
	 nop
	st	%g0, [%fp-596]
.LL522:
	ld	[%fp-1176], %g1
	sethi	%hi(owner.3177), %g2
	or	%g2, %lo(owner.3177), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g1
	st	%g1, [%fp-584]
	mov	1, %g1
	st	%g1, [%fp-588]
.LL521:
	ld	[%fp-588], %g1
	cmp	%g1, 3
	ble	.LL523
	 nop
	st	%g0, [%fp-596]
.LL523:
	ld	[%fp-1176], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-1176]
.LL519:
	ld	[%fp-1176], %g1
	cmp	%g1, 9
	ble	.LL524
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
	b	.LL525
	 nop
.LL527:
	ld	[%fp-1176], %g1
	sethi	%hi(owner.3177), %g2
	or	%g2, %lo(owner.3177), %g2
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
	be	.LL526
	 nop
	st	%g0, [%fp-596]
.LL526:
	ld	[%fp-1176], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-1176]
.LL525:
	ld	[%fp-1176], %g1
	cmp	%g1, 9
	ble	.LL527
	 nop
	ld	[%fp-596], %g1
	cmp	%g1, 0
	be	.LL528
	 nop
	ld	[%fp-1184], %g1
	or	%g1, 256, %g1
	st	%g1, [%fp-1184]
.LL528:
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
	bne	.LL529
	 nop
	ld	[%fp-1184], %g1
	or	%g1, 512, %g1
	st	%g1, [%fp-1184]
.LL529:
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
	bne	.LL530
	 nop
	ld	[%fp-1184], %g1
	or	%g1, 1024, %g1
	st	%g1, [%fp-1184]
.LL530:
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
	b	.LL531
	 nop
.LL533:
	ld	[%fp-1176], %g1
	sethi	%hi(owner.3191), %g2
	or	%g2, %lo(owner.3191), %g2
	sll	%g1, 2, %g1
	ld	[%g2+%g1], %g2
	sethi	%hi(owner.3191), %g1
	or	%g1, %lo(owner.3191), %g1
	ld	[%g1], %g1
	cmp	%g2, %g1
	be	.LL532
	 nop
	st	%g0, [%fp-540]
.LL532:
	ld	[%fp-1176], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-1176]
.LL531:
	ld	[%fp-1176], %g1
	cmp	%g1, 9
	ble	.LL533
	 nop
	ld	[%fp-540], %g1
	cmp	%g1, 0
	be	.LL534
	 nop
	ld	[%fp-1184], %g1
	or	%g1, 2048, %g1
	st	%g1, [%fp-1184]
.LL534:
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
	b	.LL535
	 nop
.LL539:
	st	%g0, [%fp-524]
	b	.LL536
	 nop
.LL538:
	ld	[%fp-1176], %g2
	ld	[%fp-524], %g4
	sethi	%hi(cell.3200), %g1
	or	%g1, %lo(cell.3200), %g3
	mov	%g2, %g1
	sll	%g1, 2, %g1
	add	%g1, %g2, %g1
	add	%g1, %g4, %g1
	sll	%g1, 2, %g1
	ld	[%g3+%g1], %g1
	cmp	%g1, 3
	be	.LL537
	 nop
	st	%g0, [%fp-520]
.LL537:
	ld	[%fp-524], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-524]
.LL536:
	ld	[%fp-524], %g1
	cmp	%g1, 4
	ble	.LL538
	 nop
	ld	[%fp-1176], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-1176]
.LL535:
	ld	[%fp-1176], %g1
	cmp	%g1, 5
	ble	.LL539
	 nop
	ld	[%fp-520], %g1
	cmp	%g1, 0
	be	.LL540
	 nop
	ld	[%fp-1184], %g2
	sethi	%hi(4096), %g1
	or	%g2, %g1, %g1
	st	%g1, [%fp-1184]
.LL540:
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
	ble	.LL545
	 nop
	mov	64, %l0
.LL545:
	cmp	%g1, %l0
	bge	.LL548
	 nop
	st	%g1, [%fp-8]
.LL547:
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
	bl	.LL547
	 nop
.LL548:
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
	ble	.LL550
	 nop
	mov	22, %g1
.LL550:
	cmp	%g2, %g1
	bge	.LL551
	 nop
	mov	%g2, %g3
	add	%g3, %g3, %g3
	add	%g3, %g2, %g2
	st	%g2, [%fp-8]
	mov	%g1, %g2
	add	%g2, %g2, %g2
	add	%g2, %g1, %l0
.LL552:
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
	bl	.LL552
	 nop
.LL551:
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
	ble	.LL555
	 nop
	mov	32, %g1
.LL555:
	cmp	%g2, %g1
	bge	.LL556
	 nop
	mov	32, %g3
	sub	%g3, %g2, %g2
	add	%g2, %g2, %g2
	st	%g2, [%fp-8]
	mov	32, %g2
	sub	%g2, %g1, %g1
	add	%g1, %g1, %g1
	mov	%g1, %l0
.LL557:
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
	bg	.LL557
	 nop
.LL556:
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
	ble	.LL560
	 nop
	mov	3, %g1
.LL560:
	cmp	%g2, %g1
	bge	.LL561
	 nop
	add	%g2, 10, %g2
	st	%g2, [%fp-8]
	add	%g1, 10, %l0
.LL562:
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
	bl	.LL562
	 nop
.LL561:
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
	ble	.LL565
	 nop
	mov	1, %g1
.LL565:
	cmp	%g2, %g1
	bge	.LL566
	 nop
	add	%g2, 7, %g2
	st	%g2, [%fp-8]
	add	%g1, 7, %l0
.LL567:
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
	bl	.LL567
	 nop
.LL566:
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
	ble	.LL570
	 nop
	mov	0, %g1
.LL570:
	cmp	%g2, %g1
	bge	.LL571
	 nop
	add	%g2, 8, %g2
	st	%g2, [%fp-8]
	add	%g1, 8, %l0
.LL572:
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
	bl	.LL572
	 nop
.LL571:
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
.LL578:
	smul	%l0, %l3, %g1
	add	%g1, %l2, %g1
	mov	%g1, %g2
	add	%g2, %g2, %g2
	add	%g2, %g1, %g1
	add	%g1, 3, %g2
	mov	%g2, %l1
	cmp	%l1, 64
	ble	.LL575
	 nop
	mov	64, %l1
.LL575:
	cmp	%g1, 64
	bge	.LL579
	 nop
	st	%g1, [%fp-8]
.LL577:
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
	bl	.LL577
	 nop
	add	%l0, 1, %l0
	b	.LL578
	 nop
.LL579:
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
.LL584:
	smul	%l0, %l2, %g1
	add	%g1, %l1, %g1
	mov	%g1, %g2
	add	%g2, %g2, %g2
	add	%g2, %g1, %g2
	add	%g2, 3, %g1
	cmp	%g1, 22
	ble	.LL581
	 nop
	mov	22, %g1
.LL581:
	cmp	%g2, 22
	bge	.LL582
	 nop
	mov	%g2, %g3
	add	%g3, %g3, %g3
	add	%g3, %g2, %g2
	st	%g2, [%fp-8]
	mov	%g1, %g2
	add	%g2, %g2, %g2
	add	%g2, %g1, %l3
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
	add	%g1, 3, %g1
	st	%g1, [%fp-8]
	ld	[%fp-8], %g1
	cmp	%g1, %l3
	bl	.LL583
	 nop
	add	%l0, 1, %l0
	b	.LL584
	 nop
.LL582:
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
.LL590:
	smul	%l0, %l2, %g1
	add	%g1, %l1, %g1
	mov	%g1, %g2
	add	%g2, %g2, %g2
	add	%g2, %g1, %g2
	add	%g2, 3, %g1
	cmp	%g1, 32
	ble	.LL587
	 nop
	mov	32, %g1
.LL587:
	cmp	%g2, 32
	bge	.LL588
	 nop
	mov	32, %g3
	sub	%g3, %g2, %g2
	add	%g2, %g2, %g2
	st	%g2, [%fp-8]
	mov	32, %g2
	sub	%g2, %g1, %g1
	add	%g1, %g1, %g1
	mov	%g1, %l3
.LL589:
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
	bg	.LL589
	 nop
	add	%l0, 1, %l0
	b	.LL590
	 nop
.LL588:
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
.LL596:
	smul	%l0, %l2, %g1
	add	%g1, %l1, %g1
	mov	%g1, %g2
	add	%g2, %g2, %g2
	add	%g2, %g1, %g2
	add	%g2, 3, %g1
	cmp	%g1, 3
	ble	.LL593
	 nop
	mov	3, %g1
.LL593:
	cmp	%g2, 3
	bge	.LL594
	 nop
	add	%g2, 10, %g2
	st	%g2, [%fp-8]
	add	%g1, 10, %l3
.LL595:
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
	bl	.LL595
	 nop
	add	%l0, 1, %l0
	b	.LL596
	 nop
.LL594:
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
.LL602:
	smul	%l0, %l2, %g1
	add	%g1, %l1, %g1
	mov	%g1, %g2
	add	%g2, %g2, %g2
	add	%g2, %g1, %g2
	add	%g2, 3, %g1
	cmp	%g1, 0
	ble	.LL599
	 nop
	mov	1, %g1
.LL599:
	cmp	%g2, 0
	bg	.LL600
	 nop
	add	%g2, 7, %g2
	st	%g2, [%fp-8]
	add	%g1, 7, %l3
.LL601:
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
	bl	.LL601
	 nop
	add	%l0, 1, %l0
	b	.LL602
	 nop
.LL600:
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
.LL608:
	smul	%l0, %l2, %g1
	add	%g1, %l1, %g1
	mov	%g1, %g2
	add	%g2, %g2, %g2
	add	%g2, %g1, %g2
	add	%g2, 3, %g1
	cmp	%g1, 0
	ble	.LL605
	 nop
	mov	0, %g1
.LL605:
	cmp	%g2, 0
	bge	.LL606
	 nop
	add	%g2, 8, %g2
	st	%g2, [%fp-8]
	add	%g1, 8, %l3
.LL607:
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
	bl	.LL607
	 nop
	add	%l0, 1, %l0
	b	.LL608
	 nop
.LL606:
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
	be	.LL611
	 nop
.LL613:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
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
	cmp	%g1, %l0
	bl	.LL612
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
	bne	.LL613
	 nop
.LL611:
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
	be	.LL616
	 nop
.LL618:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL617:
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
	bl	.LL617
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
	bne	.LL618
	 nop
.LL616:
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
	be	.LL621
	 nop
.LL623:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL622:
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
	bg	.LL622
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
	bne	.LL623
	 nop
.LL621:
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
	be	.LL626
	 nop
.LL628:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL627:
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
	bl	.LL627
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
	bne	.LL628
	 nop
.LL626:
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
	be	.LL631
	 nop
.LL633:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL632:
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
	bl	.LL632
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
	bne	.LL633
	 nop
.LL631:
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
	be	.LL636
	 nop
.LL638:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL637:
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
	bl	.LL637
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
	bne	.LL638
	 nop
.LL636:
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
	be	.LL641
	 nop
.LL643:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL642:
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
	bl	.LL642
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
	bne	.LL643
	 nop
.LL641:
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
	be	.LL646
	 nop
.LL648:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL647:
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
	bl	.LL647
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
	bne	.LL648
	 nop
.LL646:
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
	be	.LL651
	 nop
.LL653:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL652:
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
	bg	.LL652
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
	bne	.LL653
	 nop
.LL651:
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
	be	.LL656
	 nop
.LL658:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL657:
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
	bl	.LL657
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
	bne	.LL658
	 nop
.LL656:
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
	be	.LL661
	 nop
.LL663:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL662:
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
	bl	.LL662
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
	bne	.LL663
	 nop
.LL661:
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
	be	.LL666
	 nop
.LL668:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL667:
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
	bl	.LL667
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
	bne	.LL668
	 nop
.LL666:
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
	be	.LL671
	 nop
.LL673:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL672:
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
	bl	.LL672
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
	bne	.LL673
	 nop
.LL671:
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
	be	.LL676
	 nop
.LL678:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL677:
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
	bl	.LL677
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
	bne	.LL678
	 nop
.LL676:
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
	be	.LL681
	 nop
.LL683:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL682:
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
	bg	.LL682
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
	bne	.LL683
	 nop
.LL681:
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
	be	.LL686
	 nop
.LL688:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL687:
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
	bl	.LL687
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
	bne	.LL688
	 nop
.LL686:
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
	be	.LL691
	 nop
.LL693:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL692:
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
	bl	.LL692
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
	bne	.LL693
	 nop
.LL691:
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
	be	.LL696
	 nop
.LL698:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL697:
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
	bl	.LL697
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
	bne	.LL698
	 nop
.LL696:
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
	be	.LL701
	 nop
.LL703:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL702:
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
	bl	.LL702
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
	bne	.LL703
	 nop
.LL701:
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
	be	.LL706
	 nop
.LL708:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL707:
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
	bl	.LL707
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
	bne	.LL708
	 nop
.LL706:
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
	be	.LL711
	 nop
.LL713:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL712:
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
	bg	.LL712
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
	bne	.LL713
	 nop
.LL711:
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
	be	.LL716
	 nop
.LL718:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL717:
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
	bl	.LL717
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
	bne	.LL718
	 nop
.LL716:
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
	be	.LL721
	 nop
.LL723:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL722:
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
	bl	.LL722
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
	bne	.LL723
	 nop
.LL721:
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
	be	.LL726
	 nop
.LL728:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL727:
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
	bl	.LL727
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
	bne	.LL728
	 nop
.LL726:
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
	be	.LL731
	 nop
.LL733:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL732:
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
	bl	.LL732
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
	bne	.LL733
	 nop
.LL731:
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
	be	.LL736
	 nop
.LL738:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL737:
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
	bl	.LL737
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
	bne	.LL738
	 nop
.LL736:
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
	be	.LL741
	 nop
.LL743:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL742:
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
	bg	.LL742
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
	bne	.LL743
	 nop
.LL741:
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
	be	.LL746
	 nop
.LL748:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL747:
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
	bl	.LL747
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
	bne	.LL748
	 nop
.LL746:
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
	be	.LL751
	 nop
.LL753:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL752:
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
	bl	.LL752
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
	bne	.LL753
	 nop
.LL751:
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
	be	.LL756
	 nop
.LL758:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL757:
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
	bl	.LL757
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
	bne	.LL758
	 nop
.LL756:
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
	be	.LL761
	 nop
.LL763:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL762:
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
	bl	.LL762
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
	bne	.LL763
	 nop
.LL761:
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
	be	.LL766
	 nop
.LL768:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL767:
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
	bl	.LL767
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
	bne	.LL768
	 nop
.LL766:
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
	be	.LL771
	 nop
.LL773:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL772:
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
	bg	.LL772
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
	bne	.LL773
	 nop
.LL771:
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
	be	.LL776
	 nop
.LL778:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL777:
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
	bl	.LL777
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
	bne	.LL778
	 nop
.LL776:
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
	be	.LL781
	 nop
.LL783:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL782:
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
	bl	.LL782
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
	bne	.LL783
	 nop
.LL781:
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
	be	.LL786
	 nop
.LL788:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL787:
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
	bl	.LL787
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
	bne	.LL788
	 nop
.LL786:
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
	be	.LL791
	 nop
.LL793:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL792:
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
	bl	.LL792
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
	bne	.LL793
	 nop
.LL791:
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
	be	.LL796
	 nop
.LL798:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL797:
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
	bl	.LL797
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
	bne	.LL798
	 nop
.LL796:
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
	be	.LL801
	 nop
.LL803:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL802:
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
	bg	.LL802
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
	bne	.LL803
	 nop
.LL801:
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
	be	.LL806
	 nop
.LL808:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL807:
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
	bl	.LL807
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
	bne	.LL808
	 nop
.LL806:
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
	be	.LL811
	 nop
.LL813:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL812:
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
	bl	.LL812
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
	bne	.LL813
	 nop
.LL811:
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
	be	.LL816
	 nop
.LL818:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL817:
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
	bl	.LL817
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
	bne	.LL818
	 nop
.LL816:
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
	be	.LL821
	 nop
.LL823:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL822:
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
	bl	.LL822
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
	bne	.LL823
	 nop
.LL821:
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
	be	.LL826
	 nop
.LL828:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL827:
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
	bl	.LL827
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
	bne	.LL828
	 nop
.LL826:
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
	be	.LL831
	 nop
.LL833:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL832:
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
	bg	.LL832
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
	bne	.LL833
	 nop
.LL831:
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
	be	.LL836
	 nop
.LL838:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL837:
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
	bl	.LL837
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
	bne	.LL838
	 nop
.LL836:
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
	be	.LL841
	 nop
.LL843:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL842:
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
	bl	.LL842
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
	bne	.LL843
	 nop
.LL841:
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
	be	.LL846
	 nop
.LL848:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL847:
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
	bl	.LL847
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
	bne	.LL848
	 nop
.LL846:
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
	be	.LL851
	 nop
.LL853:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL852:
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
	bl	.LL852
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
	bne	.LL853
	 nop
.LL851:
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
	be	.LL856
	 nop
.LL858:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL857:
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
	bl	.LL857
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
	bne	.LL858
	 nop
.LL856:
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
	be	.LL861
	 nop
.LL863:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL862:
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
	bl	.LL862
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
	bne	.LL863
	 nop
.LL861:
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
	be	.LL866
	 nop
.LL868:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL867:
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
	bl	.LL867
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
	bne	.LL868
	 nop
.LL866:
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
	be	.LL871
	 nop
.LL873:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL872:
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
	bl	.LL872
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
	bne	.LL873
	 nop
.LL871:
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
	be	.LL876
	 nop
.LL878:
	ld	[%fp-16], %g1
	st	%g1, [%fp-8]
	ld	[%fp-12], %l0
.LL877:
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
	bl	.LL877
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
	bne	.LL878
	 nop
.LL876:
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
	ble	.LL881
	 nop
	mov	10, %l0
.LL881:
	cmp	%g1, %l0
	bge	.LL884
	 nop
	st	%g1, [%fp-4]
.LL883:
	ld	[%fp-4], %l1
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %g3
	sethi	%hi(owner.3177), %g1
	or	%g1, %lo(owner.3177), %g2
	sll	%l1, 2, %g1
	st	%g3, [%g2+%g1]
	ld	[%fp-4], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	cmp	%g1, %l0
	bl	.LL883
	 nop
.LL884:
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.66, .-openmp_test_main.omp_fn.66
	.local	owner.3177
	.common	owner.3177,40,4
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
.LL889:
	smul	%l0, %l3, %g1
	add	%g1, %l2, %g1
	add	%g1, %g1, %g1
	add	%g1, 2, %g2
	mov	%g2, %l1
	cmp	%l1, 10
	ble	.LL886
	 nop
	mov	10, %l1
.LL886:
	cmp	%g1, 10
	bge	.LL890
	 nop
	st	%g1, [%fp-4]
.LL888:
	ld	[%fp-4], %l4
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %g3
	sethi	%hi(owner.3177), %g1
	or	%g1, %lo(owner.3177), %g2
	sll	%l4, 2, %g1
	st	%g3, [%g2+%g1]
	ld	[%fp-4], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	cmp	%g1, %l1
	bl	.LL888
	 nop
	add	%l0, 1, %l0
	b	.LL889
	 nop
.LL890:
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
	be	.LL892
	 nop
.LL894:
	ld	[%fp-12], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
.LL893:
	ld	[%fp-16], %g3
	ld	[%fp-4], %g2
	add	%g3, %g2, %g2
	st	%g2, [%fp-16]
	ld	[%fp-4], %g2
	add	%g2, 1, %g2
	st	%g2, [%fp-4]
	ld	[%fp-4], %g2
	cmp	%g2, %g1
	bl	.LL893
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
	bne	.LL894
	 nop
.LL892:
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
	ble	.LL897
	 nop
	mov	%g2, %g1
.LL897:
	cmp	%g3, %g1
	bge	.LL898
	 nop
	add	%g3, %l0, %g2
	st	%g2, [%fp-60]
	add	%g1, %l0, %g1
.LL899:
	ld	[%fp+68], %g2
	mov	1, %g3
	st	%g3, [%g2+8]
	ld	[%fp-60], %g2
	add	%g2, 1, %g2
	st	%g2, [%fp-60]
	ld	[%fp-60], %g2
	cmp	%g2, %g1
	bl	.LL899
	 nop
.LL898:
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
.LL903:
	smul	%g1, %l1, %g3
	add	%g3, %o5, %g3
	add	%g3, %g3, %g3
	mov	%g3, %g4
	add	%g4, 2, %g3
	cmp	%g3, %g2
	ble	.LL900
	 nop
	mov	%g2, %g3
.LL900:
	cmp	%g4, %g2
	bge	.LL901
	 nop
	add	%g4, %l0, %g4
	st	%g4, [%fp-56]
	add	%g3, %l0, %g3
.LL902:
	ld	[%fp+68], %g4
	mov	1, %o4
	st	%o4, [%g4+8]
	ld	[%fp-56], %g4
	add	%g4, 1, %g4
	st	%g4, [%fp-56]
	ld	[%fp-56], %g4
	cmp	%g4, %g3
	bl	.LL902
	 nop
	add	%g1, 1, %g1
	b	.LL903
	 nop
.LL901:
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
	be	.LL904
	 nop
.LL906:
	ld	[%fp-52], %g1
	st	%g1, [%fp-44]
	ld	[%fp-48], %g1
.LL905:
	ld	[%fp+68], %g2
	mov	1, %g3
	st	%g3, [%g2+8]
	ld	[%fp-44], %g2
	add	%g2, 1, %g2
	st	%g2, [%fp-44]
	ld	[%fp-44], %g2
	cmp	%g2, %g1
	bl	.LL905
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
	bne	.LL906
	 nop
.LL904:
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
	be	.LL907
	 nop
.LL909:
	ld	[%fp-40], %g1
	st	%g1, [%fp-32]
	ld	[%fp-36], %g1
.LL908:
	ld	[%fp+68], %g2
	mov	1, %g3
	st	%g3, [%g2+8]
	ld	[%fp-32], %g2
	add	%g2, 1, %g2
	st	%g2, [%fp-32]
	ld	[%fp-32], %g2
	cmp	%g2, %g1
	bl	.LL908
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
	bne	.LL909
	 nop
.LL907:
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
.LL913:
	smul	%g1, %l1, %g3
	add	%g3, %o5, %g3
	add	%g3, %g3, %g3
	mov	%g3, %g4
	add	%g4, 2, %g3
	cmp	%g3, %g2
	ble	.LL910
	 nop
	mov	%g2, %g3
.LL910:
	cmp	%g4, %g2
	bge	.LL911
	 nop
	sub	%l0, %g4, %g4
	st	%g4, [%fp-28]
	sub	%l0, %g3, %g3
.LL912:
	ld	[%fp+68], %g4
	mov	1, %o4
	st	%o4, [%g4+8]
	ld	[%fp-28], %g4
	add	%g4, -1, %g4
	st	%g4, [%fp-28]
	ld	[%fp-28], %g4
	cmp	%g4, %g3
	bg	.LL912
	 nop
	add	%g1, 1, %g1
	b	.LL913
	 nop
.LL911:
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
	be	.LL914
	 nop
.LL916:
	ld	[%fp-24], %g1
	st	%g1, [%fp-16]
	ld	[%fp-20], %g1
.LL915:
	ld	[%fp+68], %g2
	mov	1, %g3
	st	%g3, [%g2+8]
	ld	[%fp-16], %g2
	add	%g2, -1, %g2
	st	%g2, [%fp-16]
	ld	[%fp-16], %g2
	cmp	%g2, %g1
	bg	.LL915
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
	bne	.LL916
	 nop
.LL914:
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
	be	.LL917
	 nop
.LL919:
	ld	[%fp-12], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %g1
.LL918:
	ld	[%fp+68], %g2
	mov	1, %g3
	st	%g3, [%g2+8]
	ld	[%fp-4], %g2
	add	%g2, 1, %g2
	st	%g2, [%fp-4]
	ld	[%fp-4], %g2
	cmp	%g2, %g1
	bl	.LL918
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
	bne	.LL919
	 nop
.LL917:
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
	be	.LL922
	 nop
.LL925:
	ld	[%fp-12], %g1
	st	%g1, [%fp-4]
	ld	[%fp-8], %l0
.LL924:
	ld	[%fp-4], %g1
	cmp	%g1, 0
	be	.LL923
	 nop
.LL926:
	ld	[%fp-4], %l1
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %g3
	sethi	%hi(owner.3191), %g1
	or	%g1, %lo(owner.3191), %g2
	sll	%l1, 2, %g1
	st	%g3, [%g2+%g1]
	ld	[%fp-4], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	cmp	%g1, %l0
	bl	.LL924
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
	bne	.LL925
	 nop
	b	.LL922
	 nop
.LL923:
	st	%g0, [%fp-16]
.LL927:
	ld	[%fp-16], %g1
	cmp	%g1, 499
	bg	.LL926
	 nop
	ld	[%fp-16], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-16]
	b	.LL927
	 nop
.LL922:
	call	GOMP_loop_end_nowait, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.70, .-openmp_test_main.omp_fn.70
	.local	owner.3191
	.common	owner.3191,160,4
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
	be	.LL930
	 nop
.LL932:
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
.LL933:
	ld	[%fp-4], %g3
	ld	[%fp-8], %o4
	sethi	%hi(cell.3200), %g2
	or	%g2, %lo(cell.3200), %g4
	mov	%g3, %g2
	sll	%g2, 2, %g2
	add	%g2, %g3, %g2
	add	%g2, %o4, %g2
	sll	%g2, 2, %g2
	mov	1, %g3
	st	%g3, [%g4+%g2]
	add	%g1, 1, %g1
	cmp	%g1, %o5
	bl	.LL931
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
	bne	.LL932
	 nop
	b	.LL930
	 nop
.LL931:
	ld	[%fp-8], %g2
	add	%g2, 1, %g2
	st	%g2, [%fp-8]
	ld	[%fp-8], %g2
	cmp	%g2, 4
	ble	.LL933
	 nop
	st	%g0, [%fp-8]
	ld	[%fp-4], %g2
	add	%g2, 1, %g2
	st	%g2, [%fp-4]
	b	.LL933
	 nop
.LL930:
	call	GOMP_loop_end_nowait, 0
	 nop
	restore
	jmp	%o7+8
	 nop
	.size	openmp_test_main.omp_fn.71, .-openmp_test_main.omp_fn.71
	.local	cell.3200
	.common	cell.3200,120,4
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
	be	.LL936
	 nop
.LL938:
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
.LL939:
	ld	[%fp-4], %g3
	ld	[%fp-8], %o3
	ld	[%fp-4], %g4
	ld	[%fp-8], %o2
	sethi	%hi(cell.3200), %g2
	or	%g2, %lo(cell.3200), %o4
	mov	%g4, %g2
	sll	%g2, 2, %g2
	add	%g2, %g4, %g2
	add	%g2, %o2, %g2
	sll	%g2, 2, %g2
	ld	[%o4+%g2], %g2
	add	%g2, 1, %o4
	sethi	%hi(cell.3200), %g2
	or	%g2, %lo(cell.3200), %g4
	mov	%g3, %g2
	sll	%g2, 2, %g2
	add	%g2, %g3, %g2
	add	%g2, %o3, %g2
	sll	%g2, 2, %g2
	st	%o4, [%g4+%g2]
	add	%g1, 1, %g1
	cmp	%g1, %o5
	bl	.LL937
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
	bne	.LL938
	 nop
	b	.LL936
	 nop
.LL937:
	ld	[%fp-8], %g2
	add	%g2, 1, %g2
	st	%g2, [%fp-8]
	ld	[%fp-8], %g2
	cmp	%g2, 4
	ble	.LL939
	 nop
	st	%g0, [%fp-8]
	ld	[%fp-4], %g2
	add	%g2, 1, %g2
	st	%g2, [%fp-4]
	b	.LL939
	 nop
.LL936:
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
	be	.LL942
	 nop
.LL944:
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
.LL945:
	ld	[%fp-4], %g3
	ld	[%fp-8], %o3
	ld	[%fp-4], %g4
	ld	[%fp-8], %o2
	sethi	%hi(cell.3200), %g2
	or	%g2, %lo(cell.3200), %o4
	mov	%g4, %g2
	sll	%g2, 2, %g2
	add	%g2, %g4, %g2
	add	%g2, %o2, %g2
	sll	%g2, 2, %g2
	ld	[%o4+%g2], %g2
	add	%g2, 1, %o4
	sethi	%hi(cell.3200), %g2
	or	%g2, %lo(cell.3200), %g4
	mov	%g3, %g2
	sll	%g2, 2, %g2
	add	%g2, %g3, %g2
	add	%g2, %o3, %g2
	sll	%g2, 2, %g2
	st	%o4, [%g4+%g2]
	add	%g1, 1, %g1
	cmp	%g1, %o5
	bl	.LL943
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
	bne	.LL944
	 nop
	b	.LL942
	 nop
.LL943:
	ld	[%fp-8], %g2
	add	%g2, 1, %g2
	st	%g2, [%fp-8]
	ld	[%fp-8], %g2
	cmp	%g2, 4
	ble	.LL945
	 nop
	st	%g0, [%fp-8]
	ld	[%fp-4], %g2
	add	%g2, 1, %g2
	st	%g2, [%fp-4]
	b	.LL945
	 nop
.LL942:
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
! 96 "validation/multicore/openmp_mmu/loop_schedules/../../../C/mmu/mmu_common.h" 1
	sta %g1, [%g2] 0x04
! 0 "" 2
	ld	[%fp+68], %g1
	ld	[%g1], %g1
	cmp	%g1, 0
	bne	.LL948
	 nop
	b	.LL956
	 nop
.LL954:
	st	%g1, [%fp-20]
	mov	512, %g1
	st	%g1, [%fp-24]
	ld	[%fp-20], %g1
	ld	[%fp-24], %g2
! 96 "validation/multicore/openmp_mmu/loop_schedules/../../../C/mmu/mmu_common.h" 1
	sta %g1, [%g2] 0x04
! 0 "" 2
	mov	1, %g1
	st	%g1, [%fp-12]
	st	%g0, [%fp-16]
	ld	[%fp-12], %g1
	ld	[%fp-16], %g2
! 96 "validation/multicore/openmp_mmu/loop_schedules/../../../C/mmu/mmu_common.h" 1
	sta %g1, [%g2] 0x04
! 0 "" 2
	st	%g0, [%fp-8]
	ld	[%fp-8], %g1
! 90 "validation/multicore/openmp_mmu/loop_schedules/../../../C/mmu/mmu_common.h" 1
	lda [%g1] 0x04, %g1
! 0 "" 2
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
	and	%g1, 1, %g1
	cmp	%g1, 0
	be	.LL950
	 nop
.LL953:
	ld	[%fp+68], %g1
	ld	[%g1+4], %g1
	cmp	%g1, 0
	be	.LL955
	 nop
.LL951:
	call	tlb_shootdown_start_on_this_core, 0
	 nop
	b	.LL955
	 nop
.LL950:
	ld	[%fp+68], %g1
	st	%g0, [%g1+8]
	b	.LL953
	 nop
.LL956:
	mov	0, %g1
	b	.LL954
	 nop
.LL948:
	call	omp_get_thread_num, 0
	 nop
	mov	%o0, %g1
	sll	%g1, 2, %g1
	ld	[%fp+68], %g2
	ld	[%g2], %g2
	add	%g2, %g1, %g1
	ld	[%g1], %g1
	b	.LL954
	 nop
.LL955:
	restore
	jmp	%o7+8
	 nop
	.size	start_mmu_on_every_core.omp_fn.74, .-start_mmu_on_every_core.omp_fn.74
	.ident	"GCC: (GNU) 4.4.3"
