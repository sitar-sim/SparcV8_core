// tree.c: recursion and a local array. sum() adds n values by halving the
// range, recursively. top4() keeps the 4 largest values in a local array.
// depth() just goes down n levels, to show the limit of 64 nested calls.

int32_t t[32] = {-748, -763, 739, 0, -45, -16, -9, -361, -824, -704, -790, 536, -298, 517, -457, -19, 698, 418, -669, 58, -952, -579, 948, 950, 82, -259, -699, 414, 113, 873, -944, 553};
int64_t total;
int64_t best[4];
int64_t reached;

int64_t sum(int64_t lo, int64_t n)
{
    if (n == 1)
        return t[lo];
    int64_t h = n / 2;
    return sum(lo, h) + sum(lo + h, n - h);
}

void top4(void)
{
    int64_t keep[4];
    for (int64_t k = 0; k < 4; k++)
        keep[k] = -1000000;
    for (int64_t i = 0; i < 32; i++) {
        int64_t v = t[i];
        for (int64_t k = 0; k < 4; k++)
            if (v > keep[k]) {
                int64_t old = keep[k];
                keep[k] = v;
                v = old;
            }
    }
    for (int64_t k = 0; k < 4; k++)
        best[k] = keep[k];
}

int64_t depth(int64_t n)
{
    reached = n;
    return n == 0 ? 0 : depth(n - 1) + 1;
}

__entry void main(void)
{
    total = sum(0, 32);
    top4();
}

__entry void too_deep(void)
{
    depth(100);
}
