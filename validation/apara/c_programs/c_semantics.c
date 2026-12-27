// Corners of C that the compiler must get right:
// - the order of memory accesses, when an index is itself an array element
//   (the scheduler must see that A[B[i]] may be any element of A);
// - an index with a side effect, evaluated once in A[i++] += x and A[i++]++;
// - the common type of ?:, and unsigned constants;
// - constants wrapped or rounded to the type of a cast or a variable;
// - &A[i] in a loop, for an array whose address needs its own register;
// - the sign of a negated zero.
//
// Compiled with compiler/apara/apcc.py. The expected results (the .vprj)
// are those of the host's C compiler (Ref check_c_on_host.py).

int64_t out[40];
double real[8];
int64_t A[4] = {5, 6, 7, 8};
int64_t B[4] = {3, 2, 1, 0};
int64_t H[4];
int32_t M[4][4];
int64_t img[4] = {2, 2, 2, 2};
int64_t far[4] __at(0x2000);
int64_t one = 1;
int64_t minus = -20;
int8_t s8 = -3;
int64_t big = 300;
float f = 1.5;
double d = 2.5;
int64_t calls;

int64_t next(void)
{
    calls = calls + 1;
    return calls;
}

void memory_order(void)
{
    A[B[3]] = 50;             // A[0]
    out[0] = A[0];            // 50
    H[img[0]] += 1;
    H[img[1]] += 1;
    H[img[2]] += 1;
    H[img[3]] += 1;
    out[1] = H[2];            // 4
    M[B[2]][B[1]] = 5;        // M[1][2]
    out[2] = M[1][2];         // 5
    M[1][2] = 6;
    out[3] = M[B[2]][B[1]];   // 6
    int64_t t[4], u[4];
    for (int64_t i = 0; i < 4; i++) {
        t[i] = 3 - i;
        u[i] = i;
    }
    t[u[0]] = 70;
    out[4] = t[0];            // 70
}

void side_effects(void)
{
    int64_t i = 0;
    out[5 + i++] = 1;
    out[5 + i++] += 10;       // out[6], once
    out[5 + i++]++;           // out[7], once
    out[8] = i;               // 3
    out[9 + next()] += 2;     // out[10]
    out[11] = calls;          // 1
}

void types(void)
{
    uint64_t five = 5;
    int8_t narrow = one ? big : s8;
    out[12] = narrow;                       // 44
    out[13] = (one ? minus : five) / 2;     // unsigned: a large positive number
    out[14] = (minus + 5UL) / 2;            // unsigned too
    real[0] = one ? f : d;                  // 1.5, as a double
    real[1] = one ? d : f;                  // 2.5
    real[2] = one ? 3 : d;                  // 3.0
}

void constants(void)
{
    uint8_t a = -1;
    int8_t b = 300;
    uint32_t c = ~0;
    int64_t e = (uint8_t) 300;
    int64_t g = (int64_t) (9007199254740993 / 1);
    double h = 0.1f;
    double k = (float) 0.1;
    out[15] = a;     // 255
    out[16] = b;     // 44
    out[17] = c;     // 4294967295
    out[18] = e;     // 44
    out[19] = g;     // 2^53 + 1
    real[3] = h;     // 0.1 rounded to a float
    real[4] = k;
}

void addresses(void)
{
    int64_t sum = 0;
    for (int64_t i = 0; i < 4; i++) {
        int64_t p = (int64_t) &far[i];
        sum = sum * 100 + (p - (int64_t) &far[0]);
        __st64(p, 11 * (i + 1));
    }
    out[20] = sum;   // 0, 8, 16, 24 in base 100
    out[21] = far[0] + 100 * far[3];   // 4411
}

void main(void)
{
    double zero = 0.0;
    memory_order();
    side_effects();
    types();
    constants();
    addresses();
    real[5] = -zero;       // -0.0
    real[6] = -d;          // -2.5
    f = -f;
    real[7] = f;           // -1.5
}
