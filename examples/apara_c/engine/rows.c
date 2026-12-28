// rows.c: the dense layer on four threads. Thread t computes rows 2t and
// 2t + 1 of y = relu(W x). Each thread has its own registers and its own
// stack, and they share the global arrays, each writing only its own rows.

int8_t W[8][16] = {{13, -1, -15, -4, 13, 3, -10, 2, -6, 14, 14, 12, 1, 20, -6, 19}, {-8, -5, 5, -6, -8, 13, 11, 2, -19, -19, -3, 10, -4, -8, 18, 2}, {8, 2, 3, -15, -6, -14, -6, 10, -8, 1, -7, 10, 19, 19, -20, 10}, {2, -15, -13, 4, -8, 10, -9, 7, 20, 1, -15, 5, 9, 5, -15, -10}, {-10, -12, -19, -11, 17, 9, -11, 19, 18, 10, 2, -11, 15, 15, -12, -19}, {-20, -14, 13, -12, 7, -8, -7, -19, -4, -7, -2, 12, -5, 17, 0, -4}, {14, 6, -12, -17, 2, 9, 17, 13, 6, 12, -12, 14, -11, 13, 12, -19}, {8, -9, 18, -20, -11, -9, -11, 10, 19, -13, 15, -17, 0, 13, 13, 15}};
int8_t x[16] = {-14, -20, 16, -11, 14, -14, 3, 19, -19, -16, -7, 19, 4, -11, 20, -4};
int64_t y[8];

int64_t dot_row(int64_t j)
{
    int64_t s = __dot("vi8", __ld64(&W[j][0]), __ld64(&x[0]));
    return __dot_acc("vi8", s, __ld64(&W[j][8]), __ld64(&x[8]));
}

__entry void rows(int64_t t)
{
    int64_t out[2];
    for (int64_t k = 0; k < 2; k++) {
        int64_t v = dot_row(2 * t + k);
        out[k] = v > 0 ? v : 0;
    }
    y[2 * t] = out[0];
    y[2 * t + 1] = out[1];
}
