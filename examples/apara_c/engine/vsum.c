// vsum.c: the sum and the largest of 16 int32 values.

int32_t v[16] = {-169, 470, -346, -96, 166, -451, -426, 340, 48, -404, -126, 96, -441, 431, 19, -281};
int64_t sum;
int64_t largest;

void main(void)
{
    int64_t s = 0;
    int64_t m = v[0];
    for (int64_t i = 0; i < 16; i++) {
        s += v[i];
        if (v[i] > m)
            m = v[i];
    }
    sum = s;
    largest = m;
}
