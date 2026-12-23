// dense.c: one dense layer of a neural network, y = relu(W x + b), with
// int8 weights and inputs, written with two small functions.

int8_t W[4][16] = {{-2, -12, -5, 5, 5, 11, -15, -10, 8, 5, 15, -3, -12, 7, 15, -3}, {6, 2, 4, -6, -11, -15, -9, -11, -6, -6, -20, 11, 17, -9, -4, -2}, {-20, -11, 6, 14, 3, 19, 16, 0, -12, 12, 19, -17, 9, 15, 5, 5}, {5, 5, -14, 10, 20, 5, -17, -8, -16, -7, 8, -10, -13, 1, 18, -17}};
int8_t x[16] = {-14, -20, 16, -11, 14, -14, 3, 19, -19, -16, -7, 19, 4, -11, 20, -4};
int32_t bias[4] = {-45, 216, -28, 85};
int64_t y[4];

// The dot product of row j of W with x: 16 elements, 8 at a time.
int64_t dot_row(int64_t j)
{
    int64_t s = __dot("vi8", __ld64(&W[j][0]), __ld64(&x[0]));
    return __dot_acc("vi8", s, __ld64(&W[j][8]), __ld64(&x[8]));
}

int64_t relu(int64_t v)
{
    return v > 0 ? v : 0;
}

void main(void)
{
    for (int64_t j = 0; j < 4; j++)
        y[j] = relu(dot_row(j) + bias[j]);
}
