#include "be.h"
extern "C" {
#include "contra.h"
int cur_bank;
obj *rec(u16 m) { return (obj *)(from6809(m) - 16); } u16 rec_addr(const obj *o) { return to6809(o); }
obj *shot(int i) { return (obj *)(mem + 0x1380 + i * 0x18); } obj *eshot(int i) { return (obj *)(mem + 0x1530 + i * 0x18); } obj *foe(int i) { return (obj *)(mem + 0x1650 + i * 0x48); } obj *enemy(int i) { return (obj *)(mem + 0x19B0 + i * 0x18); }
obj *part(obj *f, int i) { return (obj *)((u8 *)f + i * 0x18); }
const u8 *bank_a(u16 a) { return mem + 0x10000 + 10 * 0x2000 + a - 0x6000; } const u8 *rom6(u16 a) { return a >= 0x6000 && a < 0x8000 ? mem + 0x10000 + 6 * 0x2000 + a - 0x6000 : mem + a; }
const u8 *rom(u16 a) { return from6809(a); } u8 *rom_ptr(u16 a) { return from6809(a); } u16 rom_word(const u8 *p) { return p[0] << 8 | p[1]; } u16 rom6_word(const u8 *p) { return p[0] << 8 | p[1]; }
void bank_select(u8 b) { cur_bank = b; }
u16 table_addr(const u16 *t) { return to6809(t); }
const u8 *anim_entry(obj *o) { return rom6(o->anim); } void anim_store(obj *o, const u8 *e) { o->anim = to6809(e); }
const u8 *frame_of(obj *o) { return bank_a(o->anim); } void frame_store(obj *o, const u8 *u) { o->anim = to6809(u); }
const u8 *move_script_of(obj *o) { return from6809(W(o, 6)); } void move_script_store(obj *o, const u8 *u) { W(o, 6) = to6809(u); }
p16<obj> *target_of(obj *o) { return (p16<obj> *)&W(o, 0x1E); }
u8 core_cycle_colour[5]; obj *group_part(int i) { return (obj *)(mem + 0x1920 + i * 0x18); }
extern p16<p16<const u8>> palette_sets_stage[]; void palette_load(const p16<p16<const u8>> *list, u8 a); void palette_load_nr(u8 n) { palette_load(palette_sets_stage, n); }
struct bob; const struct bob *bob_ptr(obj *o) { return (const struct bob *)from6809(W(o, 6)); } void set_bob_ptr(obj *o, const struct bob *p) { W(o, 6) = to6809(p); }
}
extern "C" { void unsupported(void); }
extern "C" { u16 math_divide(u16 a, u16 b) { return b ? a / b : 0; } }
