// topk_part.c: an engine program, compiled with apcc.py: thread t sorts
// its quarter of 64 scores (descending, by a recursive quicksort), and
// keeps the sum of its 3 best in a local array before storing it. The
// recursion and the local array need a stack: each thread runs on its own
// stack region, its $r31 set by the SPARC (apara_start_c_thread).

int32_t scores[64];
int64_t top3[4];

void quicksort(int64_t lo, int64_t hi)
{
    if (lo >= hi)
        return;
    int32_t pivot = scores[(lo + hi) / 2];
    int64_t i = lo, j = hi;
    while (i <= j) {
        while (scores[i] > pivot) i++;
        while (scores[j] < pivot) j--;
        if (i <= j) {
            int32_t x = scores[i];
            scores[i] = scores[j];
            scores[j] = x;
            i++;
            j--;
        }
    }
    quicksort(lo, j);
    quicksort(i, hi);
}

__entry void sort_quarter(int64_t t)
{
    quicksort(16 * t, 16 * t + 15);
    int64_t best[3];
    for (int64_t k = 0; k < 3; k++)
        best[k] = scores[16 * t + k];
    top3[t] = best[0] + best[1] + best[2];
}
