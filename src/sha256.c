/* SHA-256 (FIPS 180-4). Plain C89, also for 16-bit compilers. */
#include <string.h>
#include "sha256.h"

static const u32 K[64] = {
    0x428a2f98UL, 0x71374491UL, 0xb5c0fbcfUL, 0xe9b5dba5UL, 0x3956c25bUL, 0x59f111f1UL, 0x923f82a4UL, 0xab1c5ed5UL,
    0xd807aa98UL, 0x12835b01UL, 0x243185beUL, 0x550c7dc3UL, 0x72be5d74UL, 0x80deb1feUL, 0x9bdc06a7UL, 0xc19bf174UL,
    0xe49b69c1UL, 0xefbe4786UL, 0x0fc19dc6UL, 0x240ca1ccUL, 0x2de92c6fUL, 0x4a7484aaUL, 0x5cb0a9dcUL, 0x76f988daUL,
    0x983e5152UL, 0xa831c66dUL, 0xb00327c8UL, 0xbf597fc7UL, 0xc6e00bf3UL, 0xd5a79147UL, 0x06ca6351UL, 0x14292967UL,
    0x27b70a85UL, 0x2e1b2138UL, 0x4d2c6dfcUL, 0x53380d13UL, 0x650a7354UL, 0x766a0abbUL, 0x81c2c92eUL, 0x92722c85UL,
    0xa2bfe8a1UL, 0xa81a664bUL, 0xc24b8b70UL, 0xc76c51a3UL, 0xd192e819UL, 0xd6990624UL, 0xf40e3585UL, 0x106aa070UL,
    0x19a4c116UL, 0x1e376c08UL, 0x2748774cUL, 0x34b0bcb5UL, 0x391c0cb3UL, 0x4ed8aa4aUL, 0x5b9cca4fUL, 0x682e6ff3UL,
    0x748f82eeUL, 0x78a5636fUL, 0x84c87814UL, 0x8cc70208UL, 0x90befffaUL, 0xa4506cebUL, 0xbef9a3f7UL, 0xc67178f2UL
};

#define ROR(x, n) (((x) >> (n)) | ((x) << (32 - (n))))

static void compress(struct sha256 *s)
{
    u32 w[64], v[8], t1, t2;
    int i;

    for (i = 0; i < 16; i++)
        w[i] = (u32)s->block[4 * i] << 24 | (u32)s->block[4 * i + 1] << 16 |
               (u32)s->block[4 * i + 2] << 8 | (u32)s->block[4 * i + 3];
    for (; i < 64; i++) {
        t1 = w[i - 2];
        t2 = w[i - 15];
        w[i] = w[i - 16] + w[i - 7] + (ROR(t1, 17) ^ ROR(t1, 19) ^ (t1 >> 10)) +
               (ROR(t2, 7) ^ ROR(t2, 18) ^ (t2 >> 3));
    }
    memcpy(v, s->state, sizeof v);
    for (i = 0; i < 64; i++) {
        t1 = v[7] + (ROR(v[4], 6) ^ ROR(v[4], 11) ^ ROR(v[4], 25)) + ((v[4] & v[5]) ^ (~v[4] & v[6])) + K[i] + w[i];
        t2 = (ROR(v[0], 2) ^ ROR(v[0], 13) ^ ROR(v[0], 22)) + ((v[0] & v[1]) ^ (v[0] & v[2]) ^ (v[1] & v[2]));
        v[7] = v[6];
        v[6] = v[5];
        v[5] = v[4];
        v[4] = v[3] + t1;
        v[3] = v[2];
        v[2] = v[1];
        v[1] = v[0];
        v[0] = t1 + t2;
    }
    for (i = 0; i < 8; i++)
        s->state[i] += v[i];
}

void sha256_init(struct sha256 *s)
{
    static const u32 start[8] = {
        0x6a09e667UL, 0xbb67ae85UL, 0x3c6ef372UL, 0xa54ff53aUL, 0x510e527fUL, 0x9b05688cUL, 0x1f83d9abUL, 0x5be0cd19UL
    };

    memcpy(s->state, start, sizeof start);
    s->length = 0;
}

void sha256_update(struct sha256 *s, const unsigned char *data, unsigned int n)
{
    unsigned int used, part;

    while (n) {
        used = (unsigned int)(s->length & 63);
        part = 64 - used < n ? 64 - used : n;
        memcpy(s->block + used, data, part);
        s->length += part;
        data += part;
        n -= part;
        if (used + part == 64)
            compress(s);
    }
}

void sha256_final(struct sha256 *s, unsigned char out[32])
{
    u32 bits = s->length << 3;
    unsigned char end[72];
    unsigned int pad = (unsigned int)((119 - (s->length & 63)) & 63) + 1;
    int i;

    memset(end, 0, sizeof end);
    end[0] = 0x80;
    for (i = 0; i < 4; i++)
        end[pad + 4 + i] = (unsigned char)(bits >> (24 - 8 * i));
    sha256_update(s, end, pad + 8);
    for (i = 0; i < 32; i++)
        out[i] = (unsigned char)(s->state[i / 4] >> (24 - 8 * (i % 4)));
}
