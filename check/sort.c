/* check/same.sh sort: qsort and qsort_r judge themselves. Every order of up to 8 elements, every row of zeros and ones up to 13 for
   the order of equal ones, a function that sorts too, odd addresses, no memory, and random arrays, also with functions that lie:
   then the order means nothing, but every element must still be there once. */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <sys/resource.h>
static unsigned long long s = 88172645463325252ull; static unsigned rnd(unsigned n) { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return (s >> 11) % n; }
static long bad, runs; static int lie; static long asked;
#define T(N) static int c##N(const void *a, const void *b) { unsigned x, y; memcpy(&x, a, 4); memcpy(&y, b, 4); asked++; if (lie == 1) return (int)rnd(3) - 1; if (lie == 2) return 1; if (lie == 3) return -1; if (lie == 4) return (x >> 20) < (y >> 20); return (x >> 20) < (y >> 20) ? -1 : (x >> 20) > (y >> 20); }
T(4) static int r4(const void *a, const void *b, void *g) { if (g != &lie) abort(); return c4(a, b); }
static int by(const void *a, const void *b) { unsigned x = *(unsigned *)a, y = *(unsigned *)b; return x < y ? -1 : x > y; }
static void large(int rounds) { static char v[70 * 3000 + 64], w[70 * 3000 + 64]; int sizes[] = {4, 8, 12, 16, 24, 32, 40, 64, 70};
  for (int round = 0; round < rounds; round++) { int z = sizes[rnd(9)], n = rnd(4) ? rnd(40) : rnd(round % 50 ? 300 : 3000), kinds = rnd(3) ? 1 + rnd(20) : 4095, shape = rnd(4), at = rnd(4) * 4; lie = rnd(3) ? 0 : 1 + rnd(4); if (n > 2 && z == 0) continue;
    if (n >= 1 << 20) continue; char *p = v + 16 + at; memset(p - 8, 0xa5, 8); memset(p + (long)n * z, 0xa5, 8);
    for (int i = 0; i < n; i++) { unsigned k = shape == 1 ? i * kinds / (n + 1) : shape == 2 ? (n - i) * kinds / (n + 1) : rnd(kinds); if (shape == 3 && rnd(20)) k = i * kinds / (n + 1); k = k << 20 | i; memcpy(p + (long)i * z, &k, 4); for (int j = 4; j < z; j++) p[(long)i * z + j] = (char)(k * 7 + j + (k >> 20)); }
    if (rnd(2)) qsort(p, n, z, c4); else qsort_r(p, n, z, r4, &lie); runs++;
    unsigned prev = 0; static unsigned seen[3000]; for (int i = 0; i < n; i++) { unsigned k; memcpy(&k, p + (long)i * z, 4); if (!lie && i && k <= prev) bad++; prev = k; seen[i] = k & 0xfffff; for (int j = 4; j < z; j++) bad += p[(long)i * z + j] != (char)(k * 7 + j + (k >> 20)); }
    char used[3000] = {0}; for (int i = 0; i < n; i++) { if (seen[i] >= (unsigned)n || used[seen[i]]++) bad++; } for (int i = 0; i < 8; i++) bad += (p[-8 + i] != (char)0xa5) + (p[(long)n * z + i] != (char)0xa5);
    if (bad) { printf("bad: size %d n %d lie %d shape %d\n", z, n, lie, shape); return; } }
}
static int d4(const void*a,const void*b){unsigned x,y;memcpy(&x,a,4);memcpy(&y,b,4);x>>=16;y>>=16;return (x>y)-(x<y);} static int Z;
static void one(unsigned*k,int n,int z){ static _Alignas(16) char buf[70000]; char*p=buf+1; memset(buf,0x5a,n*z+32); for(int i=0;i<n;i++){memset(p+i*z,0,z);memcpy(p+i*z,&k[i],4);} qsort(p,n,z,d4); runs++; unsigned q=0,seen=0; for(int i=0;i<n;i++){unsigned x;memcpy(&x,p+i*z,4); if(i&&x<=q)bad++; q=x; seen|=1u<<(x&0xffff);} if(n<32&&seen!=(n?(1u<<n)-1:0))bad++; if(buf[0]!=0x5a||p[n*z]!=0x5a)bad++; }
static int nest(const void*a,const void*b){ unsigned w[5]={5<<16,3<<16|1,3<<16|2,9<<16|3,1<<16|4}; qsort(w,5,4,d4); if(w[0]>>16!=1||w[1]!=(3<<16|1)||w[4]>>16!=9)bad++; return d4(a,b); }
static void perm(unsigned*k,int i,int n,int z){ if(i==n){one(k,n,z);return;} for(int j=i;j<n;j++){unsigned t=k[i];k[i]=k[j];k[j]=t;perm(k,i+1,n,z);t=k[i];k[i]=k[j];k[j]=t;} }
static void small(void){ int zs[]={4,8,12,40}; for(int q=0;q<4;q++){ Z=zs[q]; for(int n=0;n<=(q<2?8:7);n++){unsigned k[8];for(int i=0;i<n;i++)k[i]=i<<16|i;perm(k,0,n,Z);} for(int n=0;n<=13;n++)for(unsigned m=0;m<1u<<n;m++){unsigned k[13];for(int i=0;i<n;i++)k[i]=(m>>i&1)<<16|i;one(k,n,Z);} }
  unsigned k[300]; for(int i=0;i<300;i++)k[i]=(i*7919%97)<<16|i; qsort(k,300,4,nest); for(int i=1;i<300;i++)if(k[i]<=k[i-1])bad++;
  size_t N=3000000; unsigned*b=malloc(N*4); uint64_t s=1; for(size_t i=0;i<N;i++){s=s*6364136223846793005ull+1442695040888963407ull;b[i]=s>>40<<8;} unsigned long long sum=0; for(size_t i=0;i<N;i++)sum+=b[i]*(unsigned long long)b[i]; struct rlimit l={1<<20,1<<20}; setrlimit(RLIMIT_AS,&l); void*t=malloc(N*4); qsort(b,N,4,d4); unsigned long long s2=0; for(size_t i=0;i<N;i++){s2+=b[i]*(unsigned long long)b[i]; if(i&&b[i]>>16<b[i-1]>>16)bad++;} if(s2!=sum)bad++;
}
int main(int c, char **v) { for (int i = 0; i < 64 * (c > 1 ? atoi(v[1]) : 1); i++) rnd(2); s ^= (c > 1 ? atoi(v[1]) : 0) * 0x9e3779b97f4a7c15ull; large(c > 2 ? atoi(v[2]) : 20000); small(); printf("%ld bad\n", bad); return bad != 0; }
