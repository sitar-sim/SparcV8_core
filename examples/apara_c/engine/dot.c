// dot.c: the dot product of two vectors of 64 int8 elements, written two
// ways. scalar() multiplies one pair at a time. vector() loads 8 elements
// at once (__ld64) and multiplies and adds all 8 pairs in one $dot
// (__dot_acc).

int8_t a[64] = {-91, -78, 11, 7, -83, -39, -77, 41, 8, -85, 44, -69, -43, 61, 60, 49, -85, 47, 49, 1, -88, -44, -89, 42, -66, -26, 7, -64, 38, -70, 46, -22, 43, 74, -54, -74, 48, 46, 63, -52, -5, -76, 40, 82, -84, 44, -85, 58, -48, 27, 74, 36, 9, 98, -20, 19, 49, 16, -8, -24, -37, -54, 78, 99};
int8_t b[64] = {-38, -80, 47, -24, 34, 26, -13, 86, 14, -27, 55, -82, -70, 31, 7, -58, 93, -13, -62, 25, 7, -90, 71, -81, 95, 42, 46, -20, -13, 77, -11, 52, 27, 48, 16, -83, -77, -31, 21, 78, 70, -84, -85, 87, 79, -21, 65, 47, 74, 14, -28, 83, -2, 71, -12, -95, 18, -10, -57, 56, -71, 26, -85, -45};
int64_t result;

__entry void scalar(void)
{
    int64_t s = 0;
    for (int64_t i = 0; i < 64; i++)
        s += a[i] * b[i];
    result = s;
}

__entry void vector(void)
{
    int64_t s = 0;
    for (int64_t i = 0; i < 64; i += 8)
        s = __dot_acc("vi8", s, __ld64(&a[i]), __ld64(&b[i]));
    result = s;
}
