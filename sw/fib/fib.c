// First 12 Fibonacci numbers, written to data memory at byte address 0x100.
// Only local variables are used: this CPU has separate instruction and data
// memories, so globals/constant arrays that GCC places next to the code would
// not be readable with loads.

#define N 12

int main(void) {
    volatile unsigned int *out = (volatile unsigned int *)0x100;  // data memory word 64
    unsigned int a = 0, b = 1;

    for (int i = 0; i < N; i++) {
        out[i] = a;           // sw
        unsigned int next = a + b;
        a = b;
        b = next;
    }
    return 0;
}
