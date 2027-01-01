/* SHA-256 test vectors (FIPS 180-4) and all lengths around the padding limits, in one or many parts. */
#include <stdio.h>
#include <string.h>
#include "../src/sha256.h"

static int check(const char *name, const unsigned char *data, unsigned int n, unsigned int part, const char *wanted)
{
    struct sha256 s;
    unsigned char out[32];
    char hex[65];
    unsigned int i;

    sha256_init(&s);
    for (i = 0; i < n; i += part)
        sha256_update(&s, data + i, n - i < part ? n - i : part);
    sha256_final(&s, out);
    for (i = 0; i < 32; i++)
        sprintf(hex + 2 * i, "%02x", out[i]);
    if (strcmp(hex, wanted) == 0)
        return 0;
    printf("FAIL sha256 %s, parts of %u: %s\n", name, part, hex);
    return 1;
}

int main(void)
{
    static const char two[] = "abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq";
    static unsigned char a[1000000];
    static const struct { unsigned int n; const char *sha; } letters[] = {
        { 55, "9f4390f8d30c2dd92ec9f095b65e2b9ae9b0a925a5258e241c9f1e910f734318" },
        { 56, "b35439a4ac6f0948b6d6f9e3c6af0f5f590ce20f1bde7090ef7970686ec6738a" },
        { 63, "7d3e74a05d7db15bce4ad9ec0658ea98e3f06eeecf16b4c6fff2da457ddc2f34" },
        { 64, "ffe054fe7ae0cb6dc65c3af9b61d5209f439851db43d0ba5997337df154668eb" },
        { 1000000, "cdc76e5c9914fb9281a1c7e284d73e67f1809a48a497200e046d39ccc7112cd0" }
    };
    unsigned int i;
    int bad = 0;

    memset(a, 'a', sizeof a);
    bad += check("empty", a, 0, 1, "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855");
    bad += check("abc", (const unsigned char *)"abc", 3, 3,
                 "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad");
    bad += check("two blocks", (const unsigned char *)two, 56, 5,
                 "248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1");
    for (i = 0; i < sizeof letters / sizeof letters[0]; i++) {
        bad += check("letters", a, letters[i].n, letters[i].n, letters[i].sha);
        bad += check("letters", a, letters[i].n, 7, letters[i].sha);
    }
    printf("sha256: %s\n", bad ? "FAILED" : "ok");
    return bad != 0;
}
