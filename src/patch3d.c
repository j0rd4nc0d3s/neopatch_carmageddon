/*
 * PATCH3D.EXE: creates 3DFX.EXE from the user's own VOODO2C.EXE (Carmageddon).
 *
 * 16-bit real-mode DOS program (Open Watcom) for MS-DOS and Windows 95, 98 and ME. The same source
 * also builds with gcc, only for the tests and for CodeQL. The original is opened read-only. The
 * new file is made under a temporary name and gets its final name once its SHA-256 is correct.
 */
#include <ctype.h>
#include <signal.h>
#include <stdio.h>
#include <string.h>
#include "sha256.h"

#ifdef __DOS__
#include <dos.h>
#include <io.h>
#define IS_TTY(f) isatty(fileno(f))
#else
#include <sys/statvfs.h>
#include <unistd.h>
#define IS_TTY(f) isatty(fileno(f))
#endif

enum { OP_MOVE, OP_ADD32, OP_WRITE };

struct patch_op {
    int kind;
    unsigned long a, b, n;      /* move: from, to, length. add32: offset, count, value.
                                   write: offset, position in patch_data, length */
};

#include "patchdef.h"

#define PATH_SIZE 260
#define BUFFER_SIZE 8192

enum { DONE = 0, FAILED = 1, CANCELLED = 2 };

static unsigned char buffer[BUFFER_SIZE];
static char out_path[PATH_SIZE], tmp_path[PATH_SIZE];

static int fail(const char *message)
{
    printf("\nERROR: %s\n", message);
    return FAILED;
}

static int exists(const char *path)
{
    return access(path, 0) == 0;
}

/* Position of the file name inside a path. */
static size_t name_start(const char *path)
{
    size_t i, start = 0;

    for (i = 0; path[i]; i++)
        if (path[i] == '/' || path[i] == '\\' || path[i] == ':')
            start = i + 1;
    return start;
}

static int same_name(const char *a, const char *b)
{
    while (*a && toupper((unsigned char)*a) == toupper((unsigned char)*b)) {
        a++;
        b++;
    }
    return *a == *b;
}

/* Is there room for the new file in the folder of 'path'? */
static int enough_space(const char *path)
{
#ifdef __DOS__
    struct diskfree_t d;
    unsigned drive = 0;         /* 0 = current drive */
    unsigned long cluster;

    if (path[0] && path[1] == ':')
        drive = (unsigned)(toupper((unsigned char)path[0]) - 'A' + 1);
    if (_dos_getdiskfree(drive, &d) != 0)
        return 0;
    cluster = (unsigned long)d.sectors_per_cluster * d.bytes_per_sector;
    return cluster != 0 && d.avail_clusters >= (FILE_SIZE + cluster - 1) / cluster;
#else
    struct statvfs v;
    char folder[PATH_SIZE];
    size_t n = name_start(path);

    memcpy(folder, path, n);
    strcpy(folder + n, ".");
    return statvfs(folder, &v) == 0 && (double)v.f_bavail * (double)v.f_frsize >= (double)FILE_SIZE;
#endif
}

/* Reads the file to its end. With 'copy', also writes it there. Returns 0 if a read or write fails. */
static int hash_file(FILE *f, FILE *copy, unsigned char sha[32])
{
    struct sha256 s;
    unsigned int n, count = 0;

    sha256_init(&s);
    rewind(f);
    while ((n = (unsigned int)fread(buffer, 1, BUFFER_SIZE, f)) != 0) {
        sha256_update(&s, buffer, n);
        if (copy && fwrite(buffer, 1, n, copy) != n)
            return 0;
        if (++count % 16 == 0) {
            putchar('.');
            fflush(stdout);
        }
    }
    sha256_final(&s, sha);
    return !ferror(f);
}

static int read_at(FILE *f, unsigned long at, unsigned int n)
{
    return fseek(f, (long)at, SEEK_SET) == 0 && fread(buffer, 1, n, f) == n;
}

static int write_at(FILE *f, unsigned long at, const unsigned char *data, unsigned int n)
{
    return fseek(f, (long)at, SEEK_SET) == 0 && fwrite(data, 1, n, f) == n;
}

/* The blocks may overlap: when moving towards the end of the file, the last part goes first. */
static int move_block(FILE *f, unsigned long from, unsigned long to, unsigned long left)
{
    unsigned long at, done = 0;
    unsigned int n;

    while (left) {
        n = left < BUFFER_SIZE ? (unsigned int)left : BUFFER_SIZE;
        left -= n;
        at = to > from ? left : done;
        if (!read_at(f, from + at, n) || !write_at(f, to + at, buffer, n))
            return 0;
        done += n;
    }
    return 1;
}

static int add_numbers(FILE *f, unsigned long at, unsigned long count, unsigned long value)
{
    u32 v;
    int i;

    for (; count; count--, at += 4) {
        if (!read_at(f, at, 4))
            return 0;
        v = (u32)buffer[0] | (u32)buffer[1] << 8 | (u32)buffer[2] << 16 | (u32)buffer[3] << 24;
        v += (u32)value;
        for (i = 0; i < 4; i++)
            buffer[i] = (unsigned char)(v >> (8 * i));
        if (!write_at(f, at, buffer, 4))
            return 0;
    }
    return 1;
}

static int apply_patch(FILE *f)
{
    unsigned int i;
    int ok = 1;

    for (i = 0; ok && i < sizeof patch_ops / sizeof patch_ops[0]; i++) {
        const struct patch_op *op = &patch_ops[i];

        if (op->kind == OP_MOVE)
            ok = move_block(f, op->a, op->b, op->n);
        else if (op->kind == OP_ADD32)
            ok = add_numbers(f, op->a, op->b, op->n);
        else
            ok = write_at(f, op->a, patch_data + (unsigned int)op->b, (unsigned int)op->n);
    }
    return ok;
}

/* Writes, patches and checks the temporary file. The caller deletes it if this fails. */
static int make_file(FILE *original)
{
    unsigned char sha[32];
    FILE *f = fopen(tmp_path, "w+b");
    int ok;

    if (!f)
        return fail("Cannot create a file in that folder.");
    ok = hash_file(original, f, sha) && fflush(f) == 0 && apply_patch(f);
    if (fclose(f) != 0)
        ok = 0;
    if (!ok)
        return fail("Cannot write the new file. Is the disk full?");

    f = fopen(tmp_path, "rb");
    if (!f)
        return fail("Cannot read the new file.");
    ok = hash_file(f, NULL, sha);
    fclose(f);
    if (!ok || memcmp(sha, out_sha256, 32) != 0)
        return fail("The new file is not correct, so it was deleted.");
    return DONE;
}

static int overwrite_confirmed(void)
{
    int c, answer;

    printf("\n" OUT_NAME " already exists. Overwrite it? [y/N] ");
    fflush(stdout);
    do
        answer = getchar();
    while (answer == ' ' || answer == '\t');
    for (c = answer; c != '\n' && c != EOF;)
        c = getchar();
    return answer == 'y' || answer == 'Y';
}

static int create_output(FILE *original, const char *path)
{
    size_t folder = name_start(path);
    int i, replace, result;

    memcpy(out_path, path, folder);
    strcpy(out_path + folder, OUT_NAME);
    memcpy(tmp_path, path, folder);

    replace = exists(out_path);
    if (replace && !overwrite_confirmed()) {
        printf("Cancelled. Nothing was changed.\n");
        return CANCELLED;
    }
    if (!enough_space(path)) {
        printf("\nERROR: Not enough free disk space: %lu bytes are needed.\n", FILE_SIZE);
        return FAILED;
    }
    for (i = 0; i < 10; i++) {
        sprintf(tmp_path + folder, "3DFXTMP%d.TMP", i);
        if (!exists(tmp_path))
            break;
    }
    if (i == 10)
        return fail("Cannot create a temporary file. Delete the 3DFXTMP?.TMP files.");

    signal(SIGINT, SIG_IGN);    /* Ctrl+C must not leave the temporary file behind */
#ifdef SIGBREAK
    signal(SIGBREAK, SIG_IGN);
#endif
    printf("\nCreating " OUT_NAME " ");
    result = make_file(original);
    if (result == DONE) {
        if (replace && remove(out_path) != 0)
            result = fail("Cannot replace the old " OUT_NAME ". Is it read-only or in use?");
        else if (rename(tmp_path, out_path) != 0)
            result = fail("Cannot give the new file its name.");
    }
    if (result != DONE)
        remove(tmp_path);
    return result;
}

static int run(const char *path)
{
    FILE *original;
    unsigned char sha[32];
    long size;
    int result;

    if (strlen(path) > PATH_SIZE - 16)
        return fail("The path is too long.");
    if (same_name(path + name_start(path), OUT_NAME))
        return fail("The original file cannot be called " OUT_NAME ": that is the name of the new file.");
    original = fopen(path, "rb");
    if (!original) {
        printf("\nERROR: File not found: %s\n", path);
        printf("Copy this program to the game folder, or give the path of " SRC_NAME ".\n");
        return FAILED;
    }
    printf("Checking %s ", path);
    fflush(stdout);
    size = fseek(original, 0L, SEEK_END) == 0 ? ftell(original) : -1L;
    if (size < 0)
        result = fail("Cannot read the file.");
    else if ((unsigned long)size != FILE_SIZE) {
        printf("\nERROR: This is not the supported version of " SRC_NAME ".\n");
        printf("It has %ld bytes and it should have %lu.\n", size, FILE_SIZE);
        result = FAILED;
    } else if (!hash_file(original, NULL, sha))
        result = fail("Cannot read the file.");
    else if (memcmp(sha, src_sha256, 32) != 0)
        result = fail("This is not the supported version of " SRC_NAME ".\nIts SHA-256 is different.");
    else
        result = create_output(original, path);
    fclose(original);
    return result;
}

#ifdef __DOS__
/* Disk errors (no disk in the drive, write-protected...) come back to the program as a failed call,
   instead of the "Abort, Retry, Fail" question, which could stop it half way. */
static int __far disk_error(unsigned device, unsigned code, unsigned __far *header)
{
    (void)device;
    (void)code;
    (void)header;
    _hardresume(_HARDERR_FAIL);
    return _HARDERR_FAIL;
}
#endif

int main(int argc, char **argv)
{
    int result;

    printf("neopatch_carmageddon " VERSION " - " SRC_NAME " -> " OUT_NAME "\n\n");
    if (argc > 2 || (argc == 2 && (strcmp(argv[1], "/?") == 0 || strcmp(argv[1], "-h") == 0))) {
        printf("Usage: PATCH3D [path of " SRC_NAME "]\n\n"
               "Creates " OUT_NAME " next to your " SRC_NAME ", which is never changed.\n"
               "Exit code: 0 = done, 1 = error, 2 = cancelled.\n");
        return argc > 2 ? FAILED : DONE;
    }
#ifdef __DOS__
    _harderr(disk_error);
#endif
    result = run(argc == 2 ? argv[1] : SRC_NAME);
    if (result == DONE)
        printf("\n\nDone: " OUT_NAME " was created. " SRC_NAME " was not changed.\n");
    else if (result == FAILED)
        printf("The new file was not created.\n");
    if (IS_TTY(stdin) && IS_TTY(stdout)) {      /* so the window does not close at once */
        printf("\nPress Enter to close.");
        fflush(stdout);
        getchar();
    }
    return result;
}
