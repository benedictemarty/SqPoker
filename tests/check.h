/* SPDX-License-Identifier: EUPL-1.2 */
#ifndef CHECK_H
#define CHECK_H
#include <stdio.h>
static int failures;
#define CHECK(c) do { if (!(c)) { failures++; printf("ÉCHEC %s:%d : %s\n", __FILE__, __LINE__, #c); } } while (0)
#define CHECK_EQ(a, b) do { long x_ = (long)(a), y_ = (long)(b); if (x_ != y_) { failures++; \
    printf("ÉCHEC %s:%d : %s = $%lX, attendu $%lX\n", __FILE__, __LINE__, #a, x_, y_); } } while (0)
static inline int done(const char *n) { printf("%s : %s\n", n, failures ? "ÉCHEC" : "OK"); return failures != 0; }
#endif
