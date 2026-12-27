int64_t A[4];
int64_t B[4] = {3, 2, 1, 0};
int64_t r;

void main(void) {
    A[B[3]] = 50;
    r = A[0];
}
