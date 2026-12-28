#include <stdio.h>
#include <string.h>
#include "../analysis/pseudocode/15_sub_cpu.c"
static u8 r[0x4000]; const u8*sub_rom=r; struct com_ram com; volatile u8 P4DDR,P6DDR,PORT6;
int main(int c,char**a){FILE*f=fopen(a[1],"rb");fread(r,1,0x4000,f);fclose(f);f=fopen(a[2],"rb");u8 b[1024];long n=0,bad=0,sp=0;boot_done=0;spr_nmi();printf("checksum %02X\n",com.count);
 while(fread(b,1,1024,f)==1024){memcpy(&com,b,512);spr_nmi();n++;sp+=com.sprite_n;if(memcmp(&com,b+512,512)){if(bad++<3)for(int i=0;i<512;i++)if(((u8*)&com)[i]!=b[512+i]){printf("NMI %ld offset %X arcade %02X C %02X\n",n,i,b[512+i],((u8*)&com)[i]);break;}}}
 printf("%ld passes, %ld sprites, %ld differ\n",n,sp,bad);}
