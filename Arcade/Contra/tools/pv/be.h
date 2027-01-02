#pragma once
#include <cstdint>
#include <cstring>
#include <cstddef>
#include <type_traits>
typedef uint8_t u8; typedef int8_t s8; typedef uint32_t u32;
extern "C" uint8_t mem[0x28000]; extern "C" int cur_bank;
template <class T> struct be { uint8_t b[2];
  be() = default; template <class V, class = std::enable_if_t<std::is_arithmetic_v<V> || std::is_enum_v<V>>> constexpr be(V v) : b{ (uint8_t)((uint32_t)(int32_t)v >> 8), (uint8_t)(int32_t)v } {}
  template <class U> constexpr be(be<U> v) : b{ v.b[0], v.b[1] } {}
  constexpr operator T() const { return (T)(b[0] << 8 | b[1]); }
  #define OP(o) template <class V> be &operator o##=(V v) { return *this = (T)((T)*this o v); }
  OP(+) OP(-) OP(*) OP(/) OP(&) OP(|) OP(^) OP(<<) OP(>>) OP(%)
  #undef OP
  be &operator++() { return *this += 1; } be &operator--() { return *this -= 1; } T operator++(int) { T t = *this; *this += 1; return t; } T operator--(int) { T t = *this; *this -= 1; return t; } };
typedef be<uint16_t> u16; typedef be<int16_t> s16;
struct obj;
static inline uint16_t to6809(const void *p) { asm("" : "+r"(p)); /* no assumptions about the alignment of tables */ if (!p) return 0; long o = (const uint8_t *)p - mem; if (o >= 0x10000) return 0x6000 + (o & 0x1fff); return (uint16_t)o; }
static inline uint16_t to6809(const struct obj *p) { return p ? to6809((const void *)p) + 16 : 0; }
static inline uint8_t *from6809(uint16_t a) { return a >= 0x6000 && a < 0x8000 ? mem + 0x10000 + cur_bank * 0x2000 + a - 0x6000 : mem + a; }
extern "C" void *fn_at(uint16_t a); template <class A> struct fn16 { u16 a; void operator()(A x) const { ((void (*)(A))fn_at(a))(x); } };
template <class R, class... A> struct fnp { u16 a; R operator()(A... x) const { return ((R (*)(A...))fn_at(a))(x...); } };
struct obj; template <class T> constexpr int mid = std::is_same_v<std::remove_const_t<T>, struct obj> ? 16 : 0;   /* the 6809 keeps pointers to the middle of a record */
template <class T> struct p16 { u16 a;
  p16() = default; template <class V> p16(V *p) : a(p ? to6809((const void *)p) + mid<T> : 0) {} operator T *() const { long o = (const uint8_t *)this - mem; int s = cur_bank; if (o >= 0x10000 && o < 0x28000) cur_bank = (o - 0x10000) >> 13; T *r = (T *)(from6809(a) - mid<T>); cur_bank = s; return r; }   /* a pointer inside a bank belongs to that bank */
  T *operator->() const { return *this; } p16 &operator+=(int n) { return *this = (T *)*this + n; } p16 &operator-=(int n) { return *this = (T *)*this - n; }
  p16 &operator++() { return *this += 1; } T *operator++(int) { T *t = *this; *this += 1; return t; } p16 &operator--() { return *this -= 1; } T *operator--(int) { T *t = *this; *this -= 1; return t; } };
template <class T, int B> struct p16b { u16 a; p16b() = default; template <class V> p16b(V *p) : a(p ? to6809((const void *)p) : 0) {} template <class V> p16b(p16<V> p) : a(p.a) {} operator T *() const { int s = cur_bank; cur_bank = B < 0 ? mem[-B] : B; T *r = (T *)from6809(a); cur_bank = s; return r; }
  T &operator[](int i) const { return ((T *)*this)[i]; } p16b &operator+=(int n) { return *this = (T *)*this + n; } };
