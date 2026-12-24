/* A diagnostic, not part of the game's build (tools/dev/simlog.sh puts it in a copy of the source): what a race did, tick by tick,
   kept in memory and compared with its replay in the same session: the first differences of each kind go to the log.
   S/C: the simulation's and the decoration's random numbers (0x480150, 0x44d5b0: caller, state); N/F: objects made and freed
   (0x484f30, 0x485160: type, caller); W: the words of the player's physics record and its points. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "runtime.h"
#include "funcs.h"

typedef struct { uint32_t t, a, b; } Ev;
static struct Stream { const char *name; Ev *e; size_t n, cap, at; int shown; } st[4] = {{"S"}, {"C"}, {"N"}, {"F"}};
#define TICKS 40000u
#define RW 1792u
#define PW (14u * 64u)
static uint32_t *words; static uint8_t *have; static uint8_t seen[RW + PW];
static uint32_t mode; static int total;

static uint32_t tick(void)
{
    return R32(0x1c119a0u) - R32(0x155d3a8u) - (R32(0x1c54d04u) == 2 ? R8(0x1c3f160u) : 0);
}
static void ev(int s, uint32_t a, uint32_t b)
{
    struct Stream *q = &st[s];
    if (mode != 1 && mode != 2) return;
    Ev x = {tick(), a, b};
    if (mode == 1) {
        if (q->n == q->cap) q->e = realloc(q->e, (q->cap = q->cap ? q->cap * 2 : 65536) * sizeof *q->e);
        q->e[q->n++] = x;
    } else if (q->at < q->n) {
        Ev r = q->e[q->at++];
        if ((r.t != x.t || r.a != x.a || r.b != x.b) && q->shown < 6) {
            q->shown++;
            logmsg(LOG_ALWAYS, "SIM %s event %zu: race tick %u %08x %08x, replay tick %u %08x %08x", q->name, q->at - 1, r.t, r.a, r.b, x.t, x.a, x.b);
        }
    }
}
/* the active objects (the list at 0x1ca6be0) at each tick: type, kinds, flags, place, speed, turn, life */
#define OW 14u
static uint32_t *ob; static size_t nob, capob, ob_at[TICKS + 1]; static uint32_t ob_n[TICKS]; static int ob_shown;
static uint32_t obj_words(uint32_t o, uint32_t *w)
{
    w[0] = R32(o + 0x60) & 0xffffffu; w[1] = R32(o + 0x54) & ~0x400u;   /* 0x400: drawing's own mark */
    for (int i = 0; i < 9; i++) w[2 + i] = R32(o + 0x30 + 4 * i);
    w[11] = R32(o + 0x5c); w[12] = o; w[13] = R32(o);
    return o;
}
static void objects(uint32_t t, uint32_t m)
{
    uint32_t o = R32(0x1ca6be0u), n = 0, w[OW];
    if (m == 1) { ob_at[t] = nob; }
    for (; o && n < 4096; o = R32(o + 0x14), n++) {
        obj_words(o, w);
        if (m == 1) {
            if (nob + OW > capob) ob = realloc(ob, (capob = capob ? capob * 2 : 1u << 20) * 4);
            memcpy(ob + nob, w, sizeof w); nob += OW;
        } else if (n < ob_n[t] && ob_shown < 25) {
            uint32_t *r = ob + ob_at[t] + n * OW;
            if (memcmp(r, w, 12 * 4)) {
                ob_shown++;
                char b[900]; int k = 0;
                for (int i = 0; i < 12; i++) k += snprintf(b + k, sizeof b - (size_t)k, r[i] == w[i] ? " %x" : " [%x->%x]", r[i], w[i]);
                logmsg(LOG_ALWAYS, "SIM O tick %u object %u of %u (serial %u, %u):%s", t, n, ob_n[t], r[13], w[13], b);
            }
        }
    }
    if (m == 1) ob_n[t] = n;
    else if (n != ob_n[t] && ob_shown < 25) ob_shown++, logmsg(LOG_ALWAYS, "SIM O tick %u: %u objects -> %u", t, ob_n[t], n);
}
static int on_sim(CPU *c) { ev(0, R32(R32(c->esp) == 0x480175u ? c->esp + 4 : c->esp), R32(0x1c54ec4u)); return 0; }
static int on_cos(CPU *c) { ev(1, R32(c->esp), R32(0x1ba6690u)); return 0; }
static int on_new(CPU *c) { ev(2, R32(c->esp + 4), R32(c->esp)); return 0; }
static int on_free(CPU *c) { uint32_t o = R32(c->esp + 4); ev(3, R8(o + 0x60), R32(c->esp)); return 0; }
/* the touches (0x488070: two objects whose spheres meet, the vector between them) from tick HITS_FROM on: both objects' words 0x00-0xb8, less the list links */
#define HW (2u * 47u + 8u)
static uint32_t *hit; static size_t nhit, caphit, hit_at; static int hit_shown; static uint32_t hits_from;
static int on_hit(CPU *c)
{
    uint32_t t = tick(), w[HW], v = R32(c->esp + 12);
    if ((mode != 1 && mode != 2) || t < hits_from) return 0;
    for (int k = 0; k < 2; k++) {
        uint32_t o = R32(c->esp + 4 + 4 * k);
        for (uint32_t i = 0; i < 47; i++) w[k * 47 + i] = i >= 1 && i < 9 ? 0 : i == 0x15 ? R32(o + 0x54) & ~0x400u : i == 0x24 || i == 0x25 || i == 0x26 || i == 0x16 ? 0 : R32(o + 4 * i);
    }
    w[94] = t; w[95] = R32(v); w[96] = R32(v + 4); w[97] = R32(v + 8); w[98] = R32(c->esp + 16); w[99] = R32(c->esp + 20); w[100] = R32(c->esp); w[101] = 0;
    if (mode == 1) {
        if (nhit + HW > caphit) hit = realloc(hit, (caphit = caphit ? caphit * 2 : 1u << 20) * 4);
        memcpy(hit + nhit, w, sizeof w); nhit += HW;
    } else if (hit_at < nhit) {
        uint32_t *r = hit + hit_at; hit_at += HW;
        if (memcmp(r, w, sizeof w) && hit_shown < 8) {
            hit_shown++;
            logmsg(LOG_ALWAYS, "SIM H touch %zu: race tick %u objects %u (%06x) %u (%06x), replay tick %u objects %u (%06x) %u (%06x)", hit_at / HW, r[94], r[0], r[24] & 0xffffff, r[47], r[71] & 0xffffff,
                   w[94], w[0], w[24] & 0xffffff, w[47], w[71] & 0xffffff);
            char b[380]; int k = 0;
            for (uint32_t i = 0; i < HW && k < 340; i++) if (r[i] != w[i]) k += snprintf(b + k, sizeof b - (size_t)k, " %s+%02x %x->%x", i < 47 ? "first" : i < 94 ? "second" : "args", i < 47 ? i * 4 : i < 94 ? (i - 47) * 4 : i, r[i], w[i]);
            logmsg(LOG_ALWAYS, "SIM H  %s", b);
        }
    }
    return 0;
}
/* the contact point's words 0x487a70 never writes (INSANE_REPLAY_OLD=1 shows them as shipped), when its box is of a kind that uses them */
static int point_shown;
static int on_point(CPU *c)
{
    uint32_t t = tick(), o = R32(c->esp + 8), k = R8(o + 0x61), e = c->esp - 12;     /* its frame's last three */
    if (mode != 1 && mode != 2) return 0;
    if (k != 1 && k != 11 && k != 16) return 0;
    if (point_shown++ < 160)
        logmsg(LOG_ALWAYS, "SIM P mode %u tick %u kind %u: %08x %08x %08x at %08x, box at %08x %08x %08x", mode, t, k, R32(e), R32(e + 4), R32(e + 8), e, R32(o + 0x30), R32(o + 0x34), R32(o + 0x38));
    return 0;
}
static int on_tick(CPU *c)
{
    (void)c;
    uint32_t m = R32(0x1c54d04u), t = tick();
    if (m != mode) {
        mode = m;
        if (m == 1) { nob = 0; nhit = 0; point_shown = 0; hits_from = getenv("INSANE_HITS") ? (uint32_t)atoi(getenv("INSANE_HITS")) : 0; for (int i = 0; i < 4; i++) st[i].n = 0; if (have) memset(have, 0, TICKS); }
        if (m == 2) { for (int i = 0; i < 4; i++) st[i].at = 0, st[i].shown = 0; memset(seen, 0, sizeof seen); total = 0; ob_shown = 0; hit_at = 0; hit_shown = 0; point_shown = 0; }
        logmsg(LOG_ALWAYS, "SIM mode %u at tick %u", m, t);
    }
    if ((m != 1 && m != 2) || t >= TICKS) return 0;
    objects(t, m);
    uint32_t car = R32(0x1c4d988u);
    if (!car) return 0;
    uint32_t rec = R32(car + 0x98), pts = R32(rec + 0x1c), np = R32(rec + 0xc);
    if (!words) { words = malloc((size_t)TICKS * (RW + PW) * 4); have = calloc(TICKS, 1); }
    uint32_t *w = words + (size_t)t * (RW + PW), now[RW + PW];
    memset(now, 0, sizeof now);
    memcpy(now, gptr(rec), RW * 4);
    memcpy(now + RW, gptr(pts), (np > 64 ? 64 : np) * 56);
    if (m == 1) { if (!have[t]) memcpy(w, now, sizeof now), have[t] = 1; return 0; }
    if (!have[t] || total > 400) return 0;
    for (uint32_t i = 0; i < RW + PW; i++)
        if (!seen[i] && w[i] != now[i]) {
            seen[i] = 1;
            if (!t) continue;       /* (addresses, stale words) */
            total++;
            if (i < RW) logmsg(LOG_ALWAYS, "SIM W tick %u record+%04x: %08x -> %08x", t, i * 4, w[i], now[i]);
            else logmsg(LOG_ALWAYS, "SIM W tick %u point %u+%02x: %08x -> %08x", t, (i - RW) / 14, (i - RW) % 14 * 4, w[i], now[i]);
        }
    return 0;
}
__attribute__((constructor)) static void simlog_init(void)
{
    hook_sl_sim = on_sim; hook_sl_cos = on_cos; hook_sl_new = on_new; hook_sl_free = on_free; hook_sl_tick = on_tick; hook_sl_hit = on_hit;
    if (getenv("INSANE_REPLAY_OLD")) hook_round_box = on_point;
}
