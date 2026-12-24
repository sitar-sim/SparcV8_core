	.file	"array_sum.c"
	.section	".text"
	.align 4
	.global main
	.type	main, #function
	.proc	04
main:
	save	%sp, -136, %sp
	mov	1, %g1
	st	%g1, [%fp-36]
	mov	2, %g1
	st	%g1, [%fp-32]
	mov	3, %g1
	st	%g1, [%fp-28]
	mov	4, %g1
	st	%g1, [%fp-24]
	mov	5, %g1
	st	%g1, [%fp-20]
	st	%g0, [%fp-16]
	st	%g0, [%fp-12]
	b	.LL2
	 nop
.LL3:
	ld	[%fp-12], %g1
	sll	%g1, 2, %g1
	add	%fp, %g1, %g1
	ld	[%g1-36], %g1
	ld	[%fp-16], %g2
	add	%g2, %g1, %g1
	st	%g1, [%fp-16]
	ld	[%fp-12], %g1
	add	%g1, 1, %g1
	st	%g1, [%fp-12]
.LL2:
	ld	[%fp-12], %g1
	cmp	%g1, 4
	ble	.LL3
	 nop
	mov	15, %g1
	st	%g1, [%fp-8]
	ld	[%fp-16], %g2
	ld	[%fp-8], %g1
	xor	%g2, %g1, %g1
	subcc	%g0, %g1, %g0
	subx	%g0, -1, %g1
	st	%g1, [%fp-4]
	ld	[%fp-4], %g1
! 30 "validation/sparc_core/c/array_sum/array_sum.c" 1
	mov %g1, %o0
! 0 "" 2
! 36 "validation/sparc_core/c/array_sum/array_sum.c" 1
	ta 0
! 0 "" 2
.LL4:
	b	.LL4
	 nop
	.size	main, .-main
	.ident	"GCC: (GNU) 4.4.3"
