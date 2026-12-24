/* check/same.sh modes: numbers read and printed in all four rounding modes, compared with glibc line by line */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fenv.h>
#include <errno.h>
#include <stdint.h>
static uint64_t s; static uint64_t r64(void){s^=s<<13;s^=s>>7;s^=s<<17;return s*0x2545f4914f6cdd1dull;} static double D(uint64_t u){double d;memcpy(&d,&u,8);return d;}
int main(int c,char**v){ s=atoi(v[1])*0x9e3779b97f4a7c15ull|1; int rounds=c>2?atoi(v[2]):4000; static const int md[]={FE_TONEAREST,FE_UPWARD,FE_DOWNWARD,FE_TOWARDZERO}; for(int i=0;i<rounds;i++) for(int what=0;what<2;what++){ int m=r64()%4; char b[900]; if(what==0){ int k=r64()%8,n=0; if(r64()%2)b[n++]='-'; if(k<5){ int d=1+r64()%(k==0?4:k==1?19:40); int dot=r64()%(d+1); for(int j=0;j<d;j++){ if(j==dot&&j)b[n++]='.'; b[n++]='0'+r64()%10; } b[n]=0; if(r64()%2)sprintf(b+n,"e%d",(int)(r64()%(k<3?30:660))-(k<3?15:330)); } else if(k==5) sprintf(b+n,"0x%llx.%llxp%d",(unsigned long long)r64()>>(r64()%64),(unsigned long long)r64(),(int)(r64()%2300)-1150); else if(k==6) sprintf(b+n,"%.*e",(int)(r64()%30),D(r64()&0x7fefffffffffffff)); else strcpy(b+n,(const char*[]){"1e400","1e-400","4.9e-324","2e-324","1.7976931348623159e308","3.4028236e38","1e-46","0","1e4940","1e-4960","0x1p-1080","0x1.8p-150"}[r64()%12]);
      char*e1,*e2,*e3; fesetround(md[m]); errno=0; double a=strtod(b,&e1); int x1=errno; errno=0; float f=strtof(b,&e2); int x2=errno; errno=0; long double l=strtold(b,&e3); int x3=errno; double q=7; sscanf(b,"%lf",&q); fesetround(FE_TONEAREST); printf("%d %s | %a %d %d | %a %d | %La %d | %a\n",m,b,a,x1,(int)(e1-b),f,x2,l,x3,q); }
    else { double d=r64()%3?D((r64()&0x800fffffffffffffull)|(uint64_t)(1023+(int)(r64()%60)-30)<<52):D(r64()&0xffefffffffffffffull); if(r64()%4==0)d=(int)(r64()%2000-1000)/8.0; char f[20]; sprintf(f,"%%%d.%d%c",(int)(r64()%20),(int)(r64()%(r64()%4?8:40)),"feg"[r64()%3]); if(r64()%20==0)sprintf(f,"%%.%da",(int)(r64()%14)); fesetround(md[m]); int n=snprintf(b,900,f,d); fesetround(FE_TONEAREST); printf("%d %s %a | %d %s\n",m,f,d,n,b); } } }
