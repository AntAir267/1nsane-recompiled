/* Saved replays (.rpl) that the game reads wrongly, cannot load, or that lack something (issue #6).

   A .rpl is a header (0x440c40: map, race settings, then each driver's name, car, paint),
   then one record per frame of the race: its ticks (100 a second) and each human player's changed
   controls; 0xa7 ends it. The other cars are not in it, they are driven again [verified: decompile].

   1. Files over 64000 bytes (about five minutes at 100 fps, later at 60). The reader (0x44d070) works in a
   buffer of 64000 bytes and counts a byte off before it reads it; at the last one the count is 0 and
   it fills the buffer again (0x44cea0) first, so that byte is lost and everything after it is read one
   byte out: the player's car drives off, or the replay runs many times too fast [verified: disassembly,
   and a model of the reader at 24 alignments]. The file itself is right. Here the buffer is filled up
   before a record is read, whenever less than the longest record is left, so the game's own fill
   is not reached. A file that fits in the buffer is read exactly as before.

   2. A replay of a car or a map that isn't here. The game shows "Error loading vehicle" and goes on
   with the car it did not make: the program ends [verified: decompile; the ending seen in a run].
   Here MA_PLAYREPLAY (0x478210) looks for them first, before it takes the menu down: a message names
   what is missing and the list of replays stays. (The map is looked for as the race does, its .scn.)

   3. The player's car setup (OFF-ROAD, RACE, CUSTOM) is not in the header, so such a race drove off its
   course when played later, and a FACTORY one after a race with a setup in the same session
   [verified: decompile: only 0x4767f0 and 0x478750 write it]. Here it is written after the end mark,
   where the original and older versions never read: the player's number, the setup's 0x38 bytes, a
   version and "1NSU". A file without it is played as FACTORY, what most of them are.

   4. A knock with a point nobody set. When a round object (a loose wheel, a piece of debris) touches a box
   (a crate, a car), 0x487a70 passes on "where they met" from three words of its stack frame it never
   writes [verified: disassembly, 0x487fba and 0x487fea], so the box is pushed and turned by what earlier calls
   left there. Mostly the same in a race and its replay; when not, the box moves a little otherwise, and a few
   thousand ticks later a car can too [verified: a race recorded tick by tick against its replay]. Here
   the words are 0 in a race and in its replay. Such a race's file says so ("1NSP" before the setup's
   bytes); a file without it is played with the words as they come, as it was recorded.

   INSANE_REPLAY_OLD=1 (tests): all as shipped. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>
#include "runtime.h"
#include "funcs.h"
#include "image.h"

#define RPL_BUF         0x1c54d08u      /* the buffer, 64000 bytes (malloc) */
#define RPL_AT          0x1c54d0cu      /* the place in it */
#define RPL_COUNT       0x1c0dd08u      /* playing: bytes not read yet; recording: bytes to write */
#define RPL_FILE        0x1b84d68u      /* the file's handle */
#define RPL_ROOM        64000u
#define RPL_RECORD      256u            /* more than a record: 1 + 16 players x 8 */
#define RPL_PLAYED      0x4c6034u       /* the name of the replay being played */
#define RPL_LAST        0x4c6134u       /* ... of the last race's file */
#define RPL_DIR         0x1bc70f0u      /* the replays' folder, with its last backslash */
#define RPL_LIST        0x1bf10c8u      /* the replay list: file names */
#define RPL_LISTED      0x1bd95dcu
#define RPL_CHOSEN      0x1c52650u      /* ML_REPLAYS */
#define PLAYER          0x4c502cu       /* the player's participant (0x4767f0) */
#define PART_SIZE       0x4d8u
#define PART_TYPE       0x24u           /* 1 the player, 2 AI, 4 a network player */
#define PART_SETUP      0x74u           /* the setup's type (0 factory), then its values */
#define SETUP_LEN       0x38u
#define VARIATIONS      0x4c5e98u       /* "DMN": the letters of a map's variations */
#define IAT_READFILE    0x4bf150u
#define F_OPEN          0x44c110u       /* (name, &size): an archive's member or a loose file */
#define F_CLOSE         0x44c290u
#define F_MESSAGE       0x4a53f0u       /* (text): a message box, the game goes on */

#define TAG_LEN         (1 + SETUP_LEN + 1 + 4)
static const char point_mark[4] = {'1', 'N', 'S', 'P'};         /* (4), before the setup's bytes */
static int point_set = 1;               /* (4) this race's or replay's knocks have the point set */
static const uint8_t tag_end[5] = {1, '1', 'N', 'S', 'U'};      /* version, mark: the file's last bytes */

/* ------------------------------------------------------------------ reading on (1) */
static int all_read;                    /* the file's last byte is in the buffer */

/* 0x44d070(controls, ticks): the next record */
static int replay_read_hook(CPU *c)
{
    uint32_t buf = R32(RPL_BUF), file = R32(RPL_FILE), n = R32(RPL_COUNT);
    if (all_read || !buf || !file || n >= RPL_RECORD)
        return 0;
    memmove(gptr(buf), gptr(R32(RPL_AT)), n);
    guest_call(c, R32(IAT_READFILE), 5, file, buf + n, RPL_ROOM - n, RPL_COUNT, 0);
    uint32_t got = R32(RPL_COUNT);
    all_read = got < RPL_ROOM - n;
    W32(RPL_COUNT, n + got);
    W32(RPL_AT, buf);
    return 0;
}

/* ------------------------------------------------------------------ the setup (3) */
/* 0x441c10: a race or a replay is over: its file is ended (0x44d280, which it jumps to) and closed */
static int replay_end_hook(CPU *c)
{
    int recorded = R32(GAME_RACE_MODE) == 1 && R32(RPL_BUF) && R32(RPL_FILE);
    F_00441c10_orig(c);
    uint32_t p = R32(PLAYER);
    if (!recorded || p >= 16)
        return 1;
    uint8_t tag[TAG_LEN];
    tag[0] = (uint8_t)p;
    memcpy(tag + 1, gptr(GAME_PARTICIPANTS + PART_SIZE * p + PART_SETUP), SETUP_LEN);
    memcpy(tag + 1 + SETUP_LEN, tag_end, sizeof tag_end);
    char host[2048];
    FILE *f = path_to_host(gstr(RPL_LAST), host, sizeof host, 0) ? fopen(host, "ab") : NULL;
    int ok = f && fwrite(point_mark, 1, sizeof point_mark, f) == sizeof point_mark && fwrite(tag, 1, sizeof tag, f) == sizeof tag;
    if (f && fclose(f))
        ok = 0;
    if (!ok)
        logmsg(LOG_ALWAYS, "replays: the car's setup could not be added to %s", gstr(RPL_LAST));
    return 1;
}

static int read_tag(const char *name, uint8_t *tag, int *point)
{
    char mark[sizeof point_mark];
    char host[2048];
    FILE *f = path_to_host(name, host, sizeof host, 0) ? fopen(host, "rb") : NULL;
    if (!f)
        return 0;
    int ok = !fseek(f, -(long)TAG_LEN, SEEK_END) && fread(tag, 1, TAG_LEN, f) == TAG_LEN &&
             !memcmp(tag + 1 + SETUP_LEN, tag_end, sizeof tag_end);
    *point = ok && !fseek(f, -(long)(TAG_LEN + sizeof mark), SEEK_END) && fread(mark, 1, sizeof mark, f) == sizeof mark &&
             !memcmp(mark, point_mark, sizeof mark);
    fclose(f);
    return ok;
}

/* 0x487a70(round object, box, ...): (4) */
static int round_box_hook(CPU *c)
{
    if (point_set)
        for (uint32_t a = 12; a; a -= 4)        /* its frame's last three words, just under the return address */
            W32(c->esp - a, 0);
    return 0;
}

/* 0x44cc30: a race's file is made, or a replay's opened and its header read (before its cars load) */
static int replay_open_hook(CPU *c)
{
    F_0044cc30_orig(c);
    point_set = 1;
    if (R32(GAME_RACE_MODE) != 2 || !R32(RPL_FILE))
        return 1;
    all_read = R32(RPL_AT) - R32(RPL_BUF) + R32(RPL_COUNT) < RPL_ROOM;
    uint32_t n = R32(GAME_PARTICIPANT_COUNT);
    uint8_t tag[TAG_LEN];
    if (strcasecmp(gstr(RPL_PLAYED), gstr(RPL_LAST)))       /* (the race just driven: its setup is still there) */
        for (uint32_t p = 0; p < n && p < 16; p++) {
            uint32_t rec = GAME_PARTICIPANTS + PART_SIZE * p, type = R32(rec + PART_TYPE);
            if (type == 1 || type == 4)
                W32(rec + PART_SETUP, 0);
        }
    if (read_tag(gstr(RPL_PLAYED), tag, &point_set) && tag[0] < n && tag[0] < 16)
        memcpy(gptr(GAME_PARTICIPANTS + PART_SIZE * tag[0] + PART_SETUP), tag + 1, SETUP_LEN);
    return 1;
}

/* ------------------------------------------------------------------ what a replay needs (2) */
static uint32_t text;                   /* guest buffer for a file's name and the message */
#define TEXT_LEN 512u

static int game_file(CPU *c, const char *name)
{
    gstrncpy(text, name, TEXT_LEN);
    uint32_t f = guest_call(c, F_OPEN, 2, text, 0);
    if (f)
        guest_call(c, F_CLOSE, 1, f);
    return f != 0;
}

/* the string at *at of the header, *at moved past it; NULL if the file ends first */
static const char *header_name(const uint8_t *h, size_t n, size_t *at)
{
    const uint8_t *s = h + *at, *e = *at < n ? memchr(s, 0, n - *at) : NULL;
    if (!e)
        return NULL;
    *at = (size_t)(e - h) + 1;
    return (const char *)s;
}

/* What the replay `file` needs and isn't here, as a message (1), or nothing, or not a header we can
   read: 0, the game goes on as before. A name longer than the game's lists hold is not in them (and
   too long for 0x44c110's own 100 bytes). */
static int missing(CPU *c, const char *file, char *msg, size_t size)
{
    char host[2048], name[100], cars[256] = "";
    uint8_t h[4096];
    FILE *f = path_to_host(file, host, sizeof host, 0) ? fopen(host, "rb") : NULL;
    if (!f)
        return 0;
    size_t n = fread(h, 1, sizeof h, f), at = 1, len = 0;
    fclose(f);
    int ncars = 0;
    const char *map = header_name(h, n, &at);
    if (!map || at + 15 > n)
        return 0;
    uint32_t variation = h[at], count = h[at + 14];
    at += 15;
    for (uint32_t i = 0; i < count; i++) {
        at++;                                           /* its type */
        const char *driver = header_name(h, n, &at), *car = driver ? header_name(h, n, &at) : NULL;
        if (!car)
            return 0;
        at += 4;
        snprintf(name, sizeof name, "data\\vehicles\\%.31s\\%.31s.vht", car, car);
        if (strlen(car) <= 31 && game_file(c, name))
            continue;
        char one[40];
        snprintf(one, sizeof one, "%s\"%.31s\"", len ? ", " : "", car);
        if (strstr(cars, len ? one + 2 : one) || len + strlen(one) >= sizeof cars)
            continue;                                   /* (named already) */
        strcpy(cars + len, one);
        len += strlen(one);
        ncars++;
    }
    int no_map = 0;
    if (map[0] != '#' && variation < 4) {               /* (#...: a generated map, made for the race) */
        char v[2] = {(char)R8(VARIATIONS + variation), 0};
        snprintf(name, sizeof name, "data\\maps\\%.31s\\%.31s%s.scn", map, map, v);
        no_map = strlen(map) > 31 || !game_file(c, name);
    }
    if (!no_map && !ncars)
        return 0;
    size_t o = (size_t)snprintf(msg, size, "This replay can't be played. Not installed: ");
    if (no_map)
        o += (size_t)snprintf(msg + o, size - o, "the map \"%.31s\"%s", map, ncars ? ", " : "");
    if (ncars)
        o += (size_t)snprintf(msg + o, size - o, "the car%s %s", ncars > 1 ? "s" : "", cars);
    snprintf(msg + o, size - o, ".");
    return 1;
}

/* 0x478210(menu): MA_PLAYREPLAY, the replay chosen in the list */
static int replay_play_hook(CPU *c)
{
    uint32_t chosen = R32(RPL_CHOSEN);
    const char *name = chosen < R32(RPL_LISTED) ? gstr(R32(RPL_LIST + 4 * chosen)) : NULL;
    char file[600], msg[TEXT_LEN];
    if (!name)
        return 0;
    if (!text)
        text = galloc(TEXT_LEN);
    snprintf(file, sizeof file, "%.259s%.259s", gstr(RPL_DIR), name);
    if (!missing(c, file, msg, sizeof msg))
        return 0;
    gstrncpy(text, msg, TEXT_LEN);
    guest_call(c, F_MESSAGE, 1, text);
    c->ret = R32(c->esp);               /* return at once (cdecl): the list stays */
    c->esp += 4;
    return 1;
}

static void replays_init(void)
{
    if (getenv("INSANE_REPLAY_OLD"))
        return;
    hook_replay_read = replay_read_hook;
    hook_replay_open = replay_open_hook;
    hook_replay_end = replay_end_hook;
    hook_replay_play = replay_play_hook;
    hook_round_box = round_box_hook;
}

/* the toolkit's call at the end of each presented frame: the hooks are set at the first (the menus'),
   long before a race or a replay */
void port_frame_end(unsigned long frame)
{
    static int done;
    (void)frame;
    if (!done) {
        done = 1;
        replays_init();
    }
}
