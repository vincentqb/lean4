/*
`lean_mark_persistent` must neither store 0 into the count of an object that other threads may use
nor leave that count to be counted down. The runtime calls it on the value of every `initialize`,
`[init]` declaration and closed term, which a task may already hold. A 0 races that task's atomic
count updates. A count left as it is gets one decrement too many: the initialization code drops the
initializer's result, whose reference the global variable takes over without counting it. Such
objects get a frozen count instead, which neither increments nor decrements move.
*/
#include <lean/lean.h>

// `leanc` ships no C library headers, but links the C library.
int printf(char const * fmt, ...);

void lean_initialize_runtime_module(void);

static int g_failures = 0;
static int g_freed = 0;

static void finalize(void * data) { (void)data; g_freed++; }
static void foreach(void * data, b_lean_obj_arg fn) { (void)data; (void)fn; }

#define CHECK(cond, ...) do { \
    if (!(cond)) { \
        printf("%s:%d: ", __FILE__, __LINE__); printf(__VA_ARGS__); printf("\n"); \
        g_failures++; \
    } \
} while (0)

static int rc(lean_object * o) { return lean_internal_get_rc(o); }
static int frozen(lean_object * o) { return rc(o) != 0 && rc(o) <= LEAN_RC_STICKY; }

int main(void) {
    lean_initialize_runtime_module();
    lean_external_class * cls = lean_register_external_class(finalize, foreach);

    /* A single-threaded `parent` holds a single-threaded `own` and a thread-shared `shared`, which
       holds `inner`; another thread holds a second reference to `shared`. */
    lean_object * inner = lean_alloc_external(cls, NULL);
    lean_object * shared = lean_alloc_ctor(0, 1, 0);
    lean_ctor_set(shared, 0, inner);
    lean_mark_mt(shared);
    lean_inc(shared);
    lean_object * own = lean_alloc_ctor(0, 0, 0);
    lean_object * parent = lean_alloc_ctor(0, 2, 0);
    lean_ctor_set(parent, 0, shared);
    lean_ctor_set(parent, 1, own);

    lean_mark_persistent(parent);
    CHECK(rc(parent) == 0, "count of parent is %d, expected 0", rc(parent));
    CHECK(rc(own) == 0, "count of own is %d, expected 0", rc(own));
    CHECK(frozen(shared), "count of shared is %d, expected a frozen one", rc(shared));
    CHECK(frozen(inner), "count of inner is %d, expected a frozen one", rc(inner));

    /* The other thread drops its reference. */
    lean_dec(shared);
    CHECK(g_freed == 0, "inner was freed");
    if (g_freed == 0)
        CHECK(frozen(shared), "count of shared is %d after the drop, expected a frozen one", rc(shared));

    /* What the initialization code of an `[init]` declaration does with its value, here one that
       another thread also holds, as when the initializer registered it in a global reference:
       `x = lean_io_result_get_value(res); lean_mark_persistent(x); lean_dec_ref(res);`. */
    int freed_before = g_freed;
    lean_object * v = lean_alloc_external(cls, NULL);
    lean_mark_mt(v);
    lean_inc(v);
    lean_object * res = lean_io_result_mk_ok(v);
    lean_object * x = lean_io_result_get_value(res);
    lean_mark_persistent(x);
    lean_dec_ref(res);
    /* The other thread drops its reference: the global variable `x` still refers to the value. */
    lean_dec(v);
    CHECK(g_freed == freed_before, "the value of the global variable was freed");
    if (g_freed == freed_before)
        CHECK(frozen(x), "count of the value is %d, expected a frozen one", rc(x));

    if (g_failures != 0) {
        printf("%d check(s) failed\n", g_failures);
        return 1;
    }
    printf("ok\n");
    return 0;
}
