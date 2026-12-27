int64_t r;

int64_t fib(int64_t n) {
    if (n < 2) return n;
    return fib(n - 1) + fib(n - 2);
}

void main(void) {
    r = fib(10);
}
