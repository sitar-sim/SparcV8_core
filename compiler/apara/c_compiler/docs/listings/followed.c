int32_t A[8] = {1, 2, 3, 4, 5, 6, 7, 8};
int64_t total;

int64_t scale(int64_t x) {
    return 3 * x + 1;
}

void main(void) {
    int64_t s = 0;
    for (int64_t i = 0; i < 8; i++)
        s += scale(A[i]);
    total = s;
}
