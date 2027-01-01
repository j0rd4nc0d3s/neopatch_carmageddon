/* SHA-256 (FIPS 180-4). Plain C89, also for 16-bit compilers. */
#ifndef SHA256_H
#define SHA256_H

#include <limits.h>

#if UINT_MAX >= 0xFFFFFFFFUL
typedef unsigned int u32;
#else
typedef unsigned long u32;
#endif

struct sha256 {
    u32 state[8];
    u32 length;                 /* bytes so far: enough for files under 512 MB */
    unsigned char block[64];
};

void sha256_init(struct sha256 *s);
void sha256_update(struct sha256 *s, const unsigned char *data, unsigned int n);
void sha256_final(struct sha256 *s, unsigned char out[32]);

#endif
