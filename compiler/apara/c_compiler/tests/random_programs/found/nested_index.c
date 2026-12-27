// The scheduler took A[B[i]] for an access to B, so A[0] was read before
// the store. Fixed 2026-12: element() sets the region after the index.
int64_t A[4];
int64_t B[4] = {3, 2, 1, 0};
int64_t H[4];
int64_t r;
void main(void) {
    int64_t i = 3;
    A[B[i]] = 50;
    r = A[0];
    H[B[1]] += 1;
    H[B[1]] += 1;
    H[2] += H[B[1]];
}
