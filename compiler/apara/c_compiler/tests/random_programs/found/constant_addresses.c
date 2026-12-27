// The compiler was right, and the bundle checker was not. The store to A[0]
// and the load of A[1] may change places, but their addresses are built
// before the loop, where the checker did not look. Fixed 2026-12: it follows
// constants from block to block.
int32_t A[16] __at(0x4000);
int64_t B[16] __at(0x4800);
int64_t f(int64_t x) {
    for (int64_t i = 4; i >= 0; i -= 2) {
        A[0] *= x;
        B[0] = A[1];
    }
    return 0;
}
void main(void) {
    f(3);
}
