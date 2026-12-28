// layer_kernel.c: the engine's part of the system example. Thread t
// computes rows 4t to 4t + 3 of y = relu(W x + b): 16 rows, 32 int8
// inputs. Its local array needs a stack, so each thread is started with
// its own stack pointer.

int8_t W[16][32];
int8_t x[32];
int32_t bias[16];
int64_t y[16];

int64_t dot_row(int64_t j)
{
    int64_t s = 0;
    for (int64_t k = 0; k < 32; k += 8)
        s = __dot_acc("vi8", s, __ld64(&W[j][k]), __ld64(&x[k]));
    return s;
}

__entry void rows(int64_t t)
{
    int64_t out[4];
    for (int64_t k = 0; k < 4; k++) {
        int64_t v = dot_row(4 * t + k) + bias[4 * t + k];
        out[k] = v > 0 ? v : 0;
    }
    for (int64_t k = 0; k < 4; k++)
        y[4 * t + k] = out[k];
}
