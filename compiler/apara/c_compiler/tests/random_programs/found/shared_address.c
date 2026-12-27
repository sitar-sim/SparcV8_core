// &A[i] added i to the register that held A's address for the whole loop.
// Fixed 2026-12: the sum goes to a register of its own.
int64_t A[4] __bank(1);
int64_t r;
void main(void) {
    for (int64_t i = 0; i < 4; i++) {
        int64_t p = (int64_t) &A[i];
        __st64(p, i + 1);
        r = r * 10 + __ld64(p);
    }
}
