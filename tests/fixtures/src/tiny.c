/* elfqar test fixture: one import, one exported counter, address words in data */
extern long fpr_print(long);
long counter;
long *table[] = {&counter, 0};
const char *name = "tiny";
long fpr_main(long x) { counter += x; return fpr_print((long)name) + *table[0]; }
long fpr_modtab(void) { return (long)table; }
