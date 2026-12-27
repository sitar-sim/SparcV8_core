int64_t A[4] = {1, 2, 3, 4};
int64_t B[4];

void main(void) {
    B[0] = A[0] * A[1];
    B[1] = A[2] + 5;
    A[3] = B[0] - 1;
}
