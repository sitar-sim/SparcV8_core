// gemv_kernel.c: an engine program, compiled with apcc.py: thread t
// computes rows 4t to 4t + 3 of y = relu(W x + b), 16 rows of 64 int8
// inputs, tuned with the compiler's directives. W and x sit in different
// DMEM banks, each step loads 32 bytes of each with one $u256 load, and four
// accumulators take the four $dot of a step in one bundle.

int8_t W[16][64] __bank(0) __align(32);
int8_t x[64] __bank(1) __align(32);
int32_t bias[16];
int64_t y[16];

__entry void rows(int64_t t)
{
    for (int64_t r = 4 * t; r < 4 * t + 4; r++) {
        int64_t s0 = 0, s1 = 0, s2 = 0, s3 = 0;
        __unroll(2)
        for (int64_t k = 0; k < 64; k += 32) {
            int64_t w0, w1, w2, w3, x0, x1, x2, x3;
            __ld256(&W[r][k], w0, w1, w2, w3);
            __ld256(&x[k], x0, x1, x2, x3);
            __bundle {
                s0 = __dot_acc("vi8", s0, w0, x0);
                s1 = __dot_acc("vi8", s1, w1, x1);
                s2 = __dot_acc("vi8", s2, w2, x2);
                s3 = __dot_acc("vi8", s3, w3, x3);
            }
        }
        int64_t v = (s0 + s1) + (s2 + s3) + bias[r];
        y[r] = v > 0 ? v : 0;
    }
}
