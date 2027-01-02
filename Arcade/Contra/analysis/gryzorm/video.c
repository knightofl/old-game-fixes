// f300

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void video_reset(undefined1 param_1,char param_2)

{
  undefined1 *puVar1;
  undefined1 *puVar2;
  short sVar3;
  
  puVar2 = (undefined1 *)0x800;
  do {
    puVar1 = puVar2 + 1;
    *puVar2 = 0;
    puVar2 = puVar1;
  } while (puVar1 != (undefined1 *)0xc00);
  puVar2 = (undefined1 *)0x8004;
  do {
    puVar1 = puVar2 + 1;
    *puVar2 = 0;
    puVar2 = puVar1;
  } while (puVar1 != (undefined1 *)0x8200);
  DAT_0b05 = 0;
  DAT_6000 = 0;
  DAT_0007 = 0;
  sVar3 = 0x1c00;
  do {
    do {
      param_2 = param_2 + -1;
    } while (param_2 != '\0');
    sVar3 = sVar3 + -1;
  } while (sVar3 != 0);
  uRAM0bfe = 0xf330;
  FUN_f73d();
  uRAM0bfe = 0xf333;
  FUN_f755();
  DAT_8002 = 0x73;
  DAT_8001 = 0;
  DAT_0016 = 0xf;
  DAT_0010 = DAT_9000;
  DAT_0011 = DAT_9001;
  DAT_0014 = DAT_9004;
  DAT_0015 = DAT_9005 & 0xfb;
  DAT_280e = 0xff;
  DAT_4f02 = 0xff;
  DAT_2808 = 0xbc;
  DAT_4f00 = 0xbc;
  do {
  } while ((DAT_0007 & 2) == 0);
  _DAT_0b09 = 0xa7b;
  _DAT_0b07 = 0x800;
  uRAM0bfe = 0xf384;
  FUN_f719();
  do {
    DAT_3000 = 0xff;
    DAT_3001 = 0;
    DAT_3003 = 0;
    uRAM0bfe = 0xf398;
    FUN_f73d();
    uRAM0bfe = 0xf39b;
    FUN_f755();
    uRAM0bfe = 0xf39e;
    FUN_f76d();
    uRAM0bfe = 0xf3a1;
    FUN_f785();
    uRAM0bfe = 0xf3a4;
    FUN_f882();
  } while( true );
}


// f3a6

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void video_irq(void)

{
  byte bVar1;
  undefined1 uVar2;
  undefined1 uVar3;
  ushort uVar4;
  undefined1 *puVar5;
  undefined1 *puVar6;
  byte *pbVar8;
  byte *pbVar7;
  
  DAT_0b02 = DAT_0b02 + '\x01';
  DAT_2808 = DAT_10be + -0x58;
  DAT_280e = DAT_10c0;
  DAT_4ffc = DAT_3b3e + -0x58;
  DAT_4ffe = DAT_3b40;
  puVar5 = (undefined1 *)0x8200;
  if (_DAT_0b07 < 0x8000) {
    puVar6 = puVar5;
    pbVar7 = (undefined1 *)0x800;
    do {
      bVar1 = *pbVar7;
      uVar2 = pbVar7[1];
      uVar3 = pbVar7[2];
      pbVar8 = pbVar7 + 5;
      *(undefined2 *)(puVar6 + -2) = *(undefined2 *)(pbVar7 + 3);
      puVar6[-3] = uVar3;
      puVar5 = puVar6 + -4;
      *puVar5 = uVar2;
      puVar6[0x1fc] = bVar1 >> 4;
      puVar6 = puVar5;
      pbVar7 = pbVar7 + 5;
    } while ((short)pbVar8 <= (short)_DAT_0b07);
  }
  puVar5 = puVar5 + 1;
  uVar4 = _DAT_0b07;
  do {
    puVar5 = puVar5 + -4;
    *puVar5 = 0xf8;
    uVar4 = uVar4 + 5;
  } while ((short)uVar4 <= (short)_DAT_0b09);
  _DAT_0b09 = _DAT_0b07;
  FUN_f4a8();
  FUN_f6de();
  if (DAT_1001 == '\x02') {
    if (DAT_1007 == '\x02') {
      if (DAT_0b2c == '\x02') {
        if (DAT_1005 == '\x06') {
          FUN_f46f();
          FUN_f8ac();
          DAT_0b2d = DAT_3391;
        }
      }
      else {
        DAT_0b2c = DAT_1007;
      }
    }
    else if (DAT_1007 != DAT_0b2c) {
      DAT_0b2c = DAT_1007;
      if (DAT_1007 == '\x04') {
        FUN_f8ac();
        FUN_f46f();
      }
      else {
        FUN_f46f();
        FUN_f8ac();
      }
    }
  }
  do {
  } while (DAT_0b05 == '\0');
  DAT_0b05 = 0;
  DAT_0b02 = 0;
  return;
}


// f46f

void FUN_f46f(void)

{
  char cVar1;
  char *pcVar2;
  char *in_Y;
  
  cVar1 = '\b';
  pcVar2 = (char *)0x5e33;
  do {
    *pcVar2 = *in_Y + 'P';
    pcVar2 = pcVar2 + -1;
    cVar1 = cVar1 + -1;
    in_Y = in_Y + 1;
  } while (cVar1 != '\0');
  return;
}


// f4a8

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void FUN_f4a8(void)

{
  byte bVar1;
  byte in_DP;
  short sVar2;
  
  sVar2 = 0x800;
  if (DAT_1005 == '\x04') {
    DAT_0b01 = 0;
    FUN_f562();
    FUN_f55b();
    DAT_0b01 = 0x80;
    FUN_f52e();
    FUN_f50f();
    FUN_f520();
    bVar1 = 0;
    if (*(char *)((ushort)in_DP * 0x100 + 0xd4) == '\x05') {
      if (DAT_1201 == '\x02') {
        bVar1 = 4;
      }
      if (DAT_12c1 == '\x02') {
        bVar1 = bVar1 | 2;
      }
    }
    (**(code **)((char)bVar1 + -0xb13))();
  }
  _DAT_0b07 = sVar2 + -1;
  return;
}


// f50f

void FUN_f50f(void)

{
  byte in_DP;
  short sVar1;
  short in_U;
  
  if ((*(char *)((ushort)in_DP * 0x100 + 5) != '\x06') ||
     (*(char *)((ushort)in_DP * 0x100 + 7) != '\0')) {
    sVar1 = 0x19c0;
    DAT_0b06 = '\f';
    do {
      if (*(char *)(sVar1 + -0x10) < '\0') {
        FUN_f573();
      }
      sVar1 = sVar1 + 0x18;
      if (0xa7a < in_U) {
        return;
      }
      DAT_0b06 = DAT_0b06 + -1;
    } while (DAT_0b06 != '\0');
  }
  return;
}


// f520

void FUN_f520(void)

{
  short sVar1;
  short in_U;
  
  sVar1 = 0x1600;
  DAT_0b06 = '\x04';
  while( true ) {
    if (*(char *)(sVar1 + -0x10) < '\0') {
      FUN_f573();
    }
    sVar1 = sVar1 + 0x18;
    if (0xa7a < in_U) break;
    DAT_0b06 = DAT_0b06 + -1;
    if (DAT_0b06 == '\0') {
      return;
    }
  }
  return;
}


// f52e

void FUN_f52e(void)

{
  short sVar1;
  short in_U;
  
  sVar1 = 0x1d50;
  DAT_0b06 = '\x06';
  while( true ) {
    if (*(char *)(sVar1 + -0x10) < '\0') {
      FUN_f573();
    }
    sVar1 = sVar1 + 0x18;
    if (0xa7a < in_U) break;
    DAT_0b06 = DAT_0b06 + -1;
    if (DAT_0b06 == '\0') {
      return;
    }
  }
  return;
}


// f55b

void FUN_f55b(void)

{
  short sVar1;
  short in_U;
  
  sVar1 = 0x1660;
  DAT_0b06 = '$';
  while( true ) {
    if (*(char *)(sVar1 + -0x10) < '\0') {
      FUN_f573();
    }
    sVar1 = sVar1 + 0x18;
    if (0xa7a < in_U) break;
    DAT_0b06 = DAT_0b06 + -1;
    if (DAT_0b06 == '\0') {
      return;
    }
  }
  return;
}


// f562

void FUN_f562(void)

{
  byte in_DP;
  short sVar1;
  short in_U;
  
  if ((*(char *)((ushort)in_DP * 0x100 + 5) != '\x06') ||
     (*(char *)((ushort)in_DP * 0x100 + 7) != '\0')) {
    sVar1 = 0x1ae0;
    DAT_0b06 = '\x1a';
    do {
      if (*(char *)(sVar1 + -0x10) < '\0') {
        FUN_f573();
      }
      sVar1 = sVar1 + 0x18;
      if (0xa7a < in_U) {
        return;
      }
      DAT_0b06 = DAT_0b06 + -1;
    } while (DAT_0b06 != '\0');
  }
  return;
}


// f573

void FUN_f573(undefined1 param_1,undefined1 param_2,short param_3,undefined2 param_4,byte *param_5)

{
  byte bVar1;
  byte bVar2;
  byte *pbVar3;
  
  bVar1 = *(byte *)(param_3 + 3);
  if ((bVar1 & 8) == 0) {
    bVar1 = *(byte *)(param_3 + -7);
    if ((char)bVar1 < '\0') {
      bVar1 = bVar1 & 0xf;
    }
    bVar1 = bVar1 | DAT_0b01;
    *param_5 = bVar1;
    DAT_0b00 = (bVar1 & 3) << 1;
    param_5[1] = *(byte *)(param_3 + -8);
    param_5[2] = ~(*(char *)(param_3 + -0xc) + 0xdU);
    pbVar3 = param_5 + 4;
    param_5[3] = *(byte *)(param_3 + -10);
    bVar1 = FUN_f6ca();
    *pbVar3 = bVar1 | DAT_0b01;
    return;
  }
  bVar2 = *(byte *)(param_3 + -7);
  if ((char)bVar2 < '\0') {
    bVar2 = bVar2 & 0xf;
  }
  bVar2 = bVar2 | DAT_0b01;
  if ((bVar1 & 0x10) == 0) {
    if ((bVar1 & 0x20) == 0) {
      *param_5 = bVar2;
      param_5[5] = bVar2;
      param_5[10] = bVar2;
      param_5[0xf] = bVar2;
      DAT_0b00 = (bVar2 & 3) << 1;
      bVar2 = *(byte *)(param_3 + -8);
      if ((bVar1 & 0xc0) == 0) {
        bVar2 = bVar2 | 0x80;
        DAT_0b00 = -0x7e;
      }
      param_5[1] = bVar2;
      param_5[6] = bVar2 + 1;
      param_5[0x10] = bVar2 + 2;
      param_5[0xb] = bVar2 + 3;
    }
    else {
      *param_5 = bVar2;
      param_5[5] = bVar2;
      param_5[10] = bVar2;
      param_5[0xf] = bVar2;
      DAT_0b00 = (bVar2 & 3) << 1;
      bVar2 = *(byte *)(param_3 + -8);
      if ((bVar1 & 0xc0) == 0) {
        bVar2 = bVar2 | 0x80;
        DAT_0b00 = -0x7e;
      }
      param_5[0x10] = bVar2;
      param_5[0xb] = bVar2 + 1;
      param_5[1] = bVar2 + 2;
      param_5[6] = bVar2 + 3;
    }
  }
  else if ((bVar1 & 0x20) == 0) {
    *param_5 = bVar2;
    param_5[5] = bVar2;
    param_5[10] = bVar2;
    param_5[0xf] = bVar2;
    DAT_0b00 = (bVar2 & 3) << 1;
    bVar2 = *(byte *)(param_3 + -8);
    if ((bVar1 & 0xc0) == 0) {
      bVar2 = bVar2 | 0x80;
      DAT_0b00 = -0x7e;
    }
    param_5[6] = bVar2;
    param_5[1] = bVar2 + 1;
    param_5[0xb] = bVar2 + 2;
    param_5[0x10] = bVar2 + 3;
  }
  else {
    *param_5 = bVar2;
    param_5[5] = bVar2;
    param_5[10] = bVar2;
    param_5[0xf] = bVar2;
    DAT_0b00 = (bVar2 & 3) << 1;
    bVar2 = *(byte *)(param_3 + -8);
    if ((bVar1 & 0xc0) == 0) {
      bVar2 = bVar2 | 0x80;
      DAT_0b00 = -0x7e;
    }
    param_5[0xb] = bVar2;
    param_5[0x10] = bVar2 + 1;
    param_5[6] = bVar2 + 2;
    param_5[1] = bVar2 + 3;
  }
  bVar1 = ~(*(char *)(param_3 + -0xc) + 0xdU);
  param_5[2] = bVar1;
  param_5[7] = bVar1;
  param_5[0xc] = bVar1 - 0x10;
  param_5[0x11] = bVar1 - 0x10;
  bVar1 = *(byte *)(param_3 + -10);
  pbVar3 = param_5 + 4;
  param_5[3] = bVar1;
  param_5[0x12] = bVar1;
  bVar2 = FUN_f6ca();
  bVar2 = bVar2 | DAT_0b01;
  *pbVar3 = bVar2;
  pbVar3[0xf] = bVar2;
  if (0xef < bVar1) {
    bVar2 = bVar2 ^ 1;
  }
  pbVar3[4] = bVar1 + 0x10;
  pbVar3[9] = bVar1 + 0x10;
  pbVar3[5] = bVar2;
  pbVar3[10] = bVar2;
  return;
}


// f6ca

byte FUN_f6ca(byte param_1)

{
  byte bVar1;
  
  bVar1 = param_1;
  if (((DAT_0b01 & 0x80) != 0) && (bVar1 = param_1 + 4, (bVar1 & 8) != 0)) {
    bVar1 = param_1 + 0x44;
  }
  return bVar1;
}


// f6de

void FUN_f6de(undefined1 param_1,undefined1 param_2)

{
  undefined1 uVar1;
  byte in_CC;
  byte bVar2;
  
  bVar2 = in_CC & 0xf1;
  DAT_0010 = DAT_9000;
  DAT_0011 = DAT_9001;
  DAT_0014 = DAT_9004;
  DAT_0015 = DAT_9005 & 0xfb;
  uVar1 = FUN_f703();
  if (!(bool)(bVar2 & 1)) {
    DAT_900a = uVar1;
    DAT_900c = param_2;
  }
  return;
}


// f703

byte FUN_f703(byte param_1)

{
  short sVar1;
  byte in_DP;
  ushort uVar2;
  
  sVar1 = *(short *)((ushort)in_DP * 0x100 + 0x12);
  if (sVar1 == *(short *)((ushort)in_DP * 0x100 + 0x10)) {
    return ~param_1;
  }
  uVar2 = sVar1 + 1;
  if (!(bool)((uVar2 < 0x11ef) + (uVar2 == 0x11ef))) {
    uVar2 = 0x11b0;
  }
  *(ushort *)((ushort)in_DP * 0x100 + 0x12) = uVar2;
  return 0;
}


// f719

void FUN_f719(void)

{
  char cVar1;
  short sVar2;
  
  sVar2 = 0x7000;
  cVar1 = '\x10';
  do {
    *(undefined1 *)(sVar2 + 0xe) = 0x88;
    *(undefined1 *)(sVar2 + 0x40e) = 0x88;
    *(undefined1 *)(sVar2 + 0xc) = 0xff;
    *(undefined1 *)(sVar2 + 0x40c) = 0xff;
    *(undefined1 *)(sVar2 + 0xd) = 0;
    *(undefined1 *)(sVar2 + 0x40d) = 0;
    sVar2 = sVar2 + 0x10;
    cVar1 = cVar1 + -1;
  } while (cVar1 != '\0');
  return;
}


// f73d

void FUN_f73d(void)

{
  byte bVar1;
  undefined2 uVar2;
  byte bVar3;
  byte bVar4;
  byte *pbVar5;
  byte *pbVar6;
  undefined1 *puVar7;
  char *pcVar8;
  char *pcVar9;
  undefined2 *puVar10;
  
  pcVar8 = (char *)0xf000;
  pbVar5 = (byte *)0xb0b;
  puVar10 = (undefined2 *)((byte)((DAT_0006 & 0x30) << 2) + 0xc20);
  do {
    bVar4 = (byte)*puVar10;
    bVar3 = (byte)((short)*puVar10 >> 9) | bVar4 << 7;
    pbVar5[1] = bVar3;
    pbVar6 = pbVar5 + 1;
    *pbVar5 = bVar4 >> 3;
    bVar1 = *pbVar6;
    *pbVar6 = (char)bVar3 >> 1 & 0xf0U | (bVar4 >> 1) << 7;
    pbVar5 = pbVar5 + 2;
    *pbVar6 = bVar1 & 0xf | *pbVar6;
    puVar10 = puVar10 + 1;
  } while (pbVar5 != &DAT_0b2b);
  DAT_0b2b = '\x10';
  puVar7 = (undefined1 *)0x7200;
  do {
    uVar2 = *(undefined2 *)((char)(*pcVar8 << 1) + 0xb0b);
    puVar7[0x40f] = (char)((ushort)uVar2 >> 8);
    puVar7[0xf] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[1] << 1) + 0xb0b);
    puVar7[0x40e] = (char)((ushort)uVar2 >> 8);
    puVar7[0xe] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[2] << 1) + 0xb0b);
    puVar7[0x40d] = (char)((ushort)uVar2 >> 8);
    puVar7[0xd] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[3] << 1) + 0xb0b);
    puVar7[0x40c] = (char)((ushort)uVar2 >> 8);
    puVar7[0xc] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[4] << 1) + 0xb0b);
    puVar7[0x40b] = (char)((ushort)uVar2 >> 8);
    puVar7[0xb] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[5] << 1) + 0xb0b);
    puVar7[0x40a] = (char)((ushort)uVar2 >> 8);
    puVar7[10] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[6] << 1) + 0xb0b);
    puVar7[0x409] = (char)((ushort)uVar2 >> 8);
    puVar7[9] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[7] << 1) + 0xb0b);
    puVar7[0x408] = (char)((ushort)uVar2 >> 8);
    puVar7[8] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[8] << 1) + 0xb0b);
    puVar7[0x407] = (char)((ushort)uVar2 >> 8);
    puVar7[7] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[9] << 1) + 0xb0b);
    puVar7[0x406] = (char)((ushort)uVar2 >> 8);
    puVar7[6] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[10] << 1) + 0xb0b);
    puVar7[0x405] = (char)((ushort)uVar2 >> 8);
    puVar7[5] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[0xb] << 1) + 0xb0b);
    puVar7[0x404] = (char)((ushort)uVar2 >> 8);
    puVar7[4] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[0xc] << 1) + 0xb0b);
    puVar7[0x403] = (char)((ushort)uVar2 >> 8);
    puVar7[3] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[0xd] << 1) + 0xb0b);
    puVar7[0x402] = (char)((ushort)uVar2 >> 8);
    puVar7[2] = (char)uVar2;
    pcVar9 = pcVar8 + 0xf;
    uVar2 = *(undefined2 *)((char)(pcVar8[0xe] << 1) + 0xb0b);
    puVar7[0x401] = (char)((ushort)uVar2 >> 8);
    puVar7[1] = (char)uVar2;
    pcVar8 = pcVar8 + 0x10;
    uVar2 = *(undefined2 *)((char)(*pcVar9 << 1) + 0xb0b);
    puVar7[0x400] = (char)((ushort)uVar2 >> 8);
    *puVar7 = (char)uVar2;
    DAT_0b2b = DAT_0b2b + -1;
    puVar7 = puVar7 + 0x10;
  } while (DAT_0b2b != '\0');
  return;
}


// f755

void FUN_f755(void)

{
  byte bVar1;
  undefined2 uVar2;
  byte bVar3;
  byte bVar4;
  byte *pbVar5;
  byte *pbVar6;
  undefined1 *puVar7;
  char *pcVar8;
  char *pcVar9;
  undefined2 *puVar10;
  
  pcVar8 = (char *)0xf100;
  pbVar5 = (byte *)0xb0b;
  puVar10 = (undefined2 *)((byte)((DAT_0066 & 0x30) << 2) + 0xc20);
  do {
    bVar4 = (byte)*puVar10;
    bVar3 = (byte)((short)*puVar10 >> 9) | bVar4 << 7;
    pbVar5[1] = bVar3;
    pbVar6 = pbVar5 + 1;
    *pbVar5 = bVar4 >> 3;
    bVar1 = *pbVar6;
    *pbVar6 = (char)bVar3 >> 1 & 0xf0U | (bVar4 >> 1) << 7;
    pbVar5 = pbVar5 + 2;
    *pbVar6 = bVar1 & 0xf | *pbVar6;
    puVar10 = puVar10 + 1;
  } while (pbVar5 != &DAT_0b2b);
  DAT_0b2b = '\x10';
  puVar7 = (undefined1 *)0x7300;
  do {
    uVar2 = *(undefined2 *)((char)(*pcVar8 << 1) + 0xb0b);
    puVar7[0x40f] = (char)((ushort)uVar2 >> 8);
    puVar7[0xf] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[1] << 1) + 0xb0b);
    puVar7[0x40e] = (char)((ushort)uVar2 >> 8);
    puVar7[0xe] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[2] << 1) + 0xb0b);
    puVar7[0x40d] = (char)((ushort)uVar2 >> 8);
    puVar7[0xd] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[3] << 1) + 0xb0b);
    puVar7[0x40c] = (char)((ushort)uVar2 >> 8);
    puVar7[0xc] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[4] << 1) + 0xb0b);
    puVar7[0x40b] = (char)((ushort)uVar2 >> 8);
    puVar7[0xb] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[5] << 1) + 0xb0b);
    puVar7[0x40a] = (char)((ushort)uVar2 >> 8);
    puVar7[10] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[6] << 1) + 0xb0b);
    puVar7[0x409] = (char)((ushort)uVar2 >> 8);
    puVar7[9] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[7] << 1) + 0xb0b);
    puVar7[0x408] = (char)((ushort)uVar2 >> 8);
    puVar7[8] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[8] << 1) + 0xb0b);
    puVar7[0x407] = (char)((ushort)uVar2 >> 8);
    puVar7[7] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[9] << 1) + 0xb0b);
    puVar7[0x406] = (char)((ushort)uVar2 >> 8);
    puVar7[6] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[10] << 1) + 0xb0b);
    puVar7[0x405] = (char)((ushort)uVar2 >> 8);
    puVar7[5] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[0xb] << 1) + 0xb0b);
    puVar7[0x404] = (char)((ushort)uVar2 >> 8);
    puVar7[4] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[0xc] << 1) + 0xb0b);
    puVar7[0x403] = (char)((ushort)uVar2 >> 8);
    puVar7[3] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[0xd] << 1) + 0xb0b);
    puVar7[0x402] = (char)((ushort)uVar2 >> 8);
    puVar7[2] = (char)uVar2;
    pcVar9 = pcVar8 + 0xf;
    uVar2 = *(undefined2 *)((char)(pcVar8[0xe] << 1) + 0xb0b);
    puVar7[0x401] = (char)((ushort)uVar2 >> 8);
    puVar7[1] = (char)uVar2;
    pcVar8 = pcVar8 + 0x10;
    uVar2 = *(undefined2 *)((char)(*pcVar9 << 1) + 0xb0b);
    puVar7[0x400] = (char)((ushort)uVar2 >> 8);
    *puVar7 = (char)uVar2;
    DAT_0b2b = DAT_0b2b + -1;
    puVar7 = puVar7 + 0x10;
  } while (DAT_0b2b != '\0');
  return;
}


// f76d

void FUN_f76d(void)

{
  byte bVar1;
  undefined2 uVar2;
  byte bVar3;
  byte bVar4;
  byte *pbVar5;
  byte *pbVar6;
  undefined1 *puVar7;
  char *pcVar8;
  char *pcVar9;
  undefined2 *puVar10;
  
  pcVar8 = (char *)0xf200;
  pbVar5 = (byte *)0xb0b;
  puVar10 = (undefined2 *)((byte)((DAT_0066 & 0x30) << 2) + 0xc00);
  do {
    bVar4 = (byte)*puVar10;
    bVar3 = (byte)((short)*puVar10 >> 9) | bVar4 << 7;
    pbVar5[1] = bVar3;
    pbVar6 = pbVar5 + 1;
    *pbVar5 = bVar4 >> 3;
    bVar1 = *pbVar6;
    *pbVar6 = (char)bVar3 >> 1 & 0xf0U | (bVar4 >> 1) << 7;
    pbVar5 = pbVar5 + 2;
    *pbVar6 = bVar1 & 0xf | *pbVar6;
    puVar10 = puVar10 + 1;
  } while (pbVar5 != &DAT_0b2b);
  DAT_0b2b = '\b';
  puVar7 = (undefined1 *)0x7180;
  do {
    uVar2 = *(undefined2 *)((char)(*pcVar8 << 1) + 0xb0b);
    puVar7[0x40f] = (char)((ushort)uVar2 >> 8);
    puVar7[0xf] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[1] << 1) + 0xb0b);
    puVar7[0x40e] = (char)((ushort)uVar2 >> 8);
    puVar7[0xe] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[2] << 1) + 0xb0b);
    puVar7[0x40d] = (char)((ushort)uVar2 >> 8);
    puVar7[0xd] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[3] << 1) + 0xb0b);
    puVar7[0x40c] = (char)((ushort)uVar2 >> 8);
    puVar7[0xc] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[4] << 1) + 0xb0b);
    puVar7[0x40b] = (char)((ushort)uVar2 >> 8);
    puVar7[0xb] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[5] << 1) + 0xb0b);
    puVar7[0x40a] = (char)((ushort)uVar2 >> 8);
    puVar7[10] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[6] << 1) + 0xb0b);
    puVar7[0x409] = (char)((ushort)uVar2 >> 8);
    puVar7[9] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[7] << 1) + 0xb0b);
    puVar7[0x408] = (char)((ushort)uVar2 >> 8);
    puVar7[8] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[8] << 1) + 0xb0b);
    puVar7[0x407] = (char)((ushort)uVar2 >> 8);
    puVar7[7] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[9] << 1) + 0xb0b);
    puVar7[0x406] = (char)((ushort)uVar2 >> 8);
    puVar7[6] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[10] << 1) + 0xb0b);
    puVar7[0x405] = (char)((ushort)uVar2 >> 8);
    puVar7[5] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[0xb] << 1) + 0xb0b);
    puVar7[0x404] = (char)((ushort)uVar2 >> 8);
    puVar7[4] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[0xc] << 1) + 0xb0b);
    puVar7[0x403] = (char)((ushort)uVar2 >> 8);
    puVar7[3] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[0xd] << 1) + 0xb0b);
    puVar7[0x402] = (char)((ushort)uVar2 >> 8);
    puVar7[2] = (char)uVar2;
    pcVar9 = pcVar8 + 0xf;
    uVar2 = *(undefined2 *)((char)(pcVar8[0xe] << 1) + 0xb0b);
    puVar7[0x401] = (char)((ushort)uVar2 >> 8);
    puVar7[1] = (char)uVar2;
    pcVar8 = pcVar8 + 0x10;
    uVar2 = *(undefined2 *)((char)(*pcVar9 << 1) + 0xb0b);
    puVar7[0x400] = (char)((ushort)uVar2 >> 8);
    *puVar7 = (char)uVar2;
    DAT_0b2b = DAT_0b2b + -1;
    puVar7 = puVar7 + 0x10;
  } while (DAT_0b2b != '\0');
  return;
}


// f785

void FUN_f785(void)

{
  byte bVar1;
  undefined2 uVar2;
  byte bVar3;
  byte bVar4;
  byte *pbVar5;
  byte *pbVar6;
  undefined1 *puVar7;
  char *pcVar8;
  char *pcVar9;
  undefined2 *puVar10;
  
  pcVar8 = (char *)0xfd00;
  pbVar5 = (byte *)0xb0b;
  puVar10 = (undefined2 *)((byte)((DAT_0006 & 0x30) << 2) + 0xc00);
  do {
    bVar4 = (byte)*puVar10;
    bVar3 = (byte)((short)*puVar10 >> 9) | bVar4 << 7;
    pbVar5[1] = bVar3;
    pbVar6 = pbVar5 + 1;
    *pbVar5 = bVar4 >> 3;
    bVar1 = *pbVar6;
    *pbVar6 = (char)bVar3 >> 1 & 0xf0U | (bVar4 >> 1) << 7;
    pbVar5 = pbVar5 + 2;
    *pbVar6 = bVar1 & 0xf | *pbVar6;
    puVar10 = puVar10 + 1;
  } while (pbVar5 != &DAT_0b2b);
  DAT_0b2b = '\b';
  puVar7 = (undefined1 *)0x7100;
  do {
    uVar2 = *(undefined2 *)((char)(*pcVar8 << 1) + 0xb0b);
    puVar7[0x40f] = (char)((ushort)uVar2 >> 8);
    puVar7[0xf] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[1] << 1) + 0xb0b);
    puVar7[0x40e] = (char)((ushort)uVar2 >> 8);
    puVar7[0xe] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[2] << 1) + 0xb0b);
    puVar7[0x40d] = (char)((ushort)uVar2 >> 8);
    puVar7[0xd] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[3] << 1) + 0xb0b);
    puVar7[0x40c] = (char)((ushort)uVar2 >> 8);
    puVar7[0xc] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[4] << 1) + 0xb0b);
    puVar7[0x40b] = (char)((ushort)uVar2 >> 8);
    puVar7[0xb] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[5] << 1) + 0xb0b);
    puVar7[0x40a] = (char)((ushort)uVar2 >> 8);
    puVar7[10] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[6] << 1) + 0xb0b);
    puVar7[0x409] = (char)((ushort)uVar2 >> 8);
    puVar7[9] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[7] << 1) + 0xb0b);
    puVar7[0x408] = (char)((ushort)uVar2 >> 8);
    puVar7[8] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[8] << 1) + 0xb0b);
    puVar7[0x407] = (char)((ushort)uVar2 >> 8);
    puVar7[7] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[9] << 1) + 0xb0b);
    puVar7[0x406] = (char)((ushort)uVar2 >> 8);
    puVar7[6] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[10] << 1) + 0xb0b);
    puVar7[0x405] = (char)((ushort)uVar2 >> 8);
    puVar7[5] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[0xb] << 1) + 0xb0b);
    puVar7[0x404] = (char)((ushort)uVar2 >> 8);
    puVar7[4] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[0xc] << 1) + 0xb0b);
    puVar7[0x403] = (char)((ushort)uVar2 >> 8);
    puVar7[3] = (char)uVar2;
    uVar2 = *(undefined2 *)((char)(pcVar8[0xd] << 1) + 0xb0b);
    puVar7[0x402] = (char)((ushort)uVar2 >> 8);
    puVar7[2] = (char)uVar2;
    pcVar9 = pcVar8 + 0xf;
    uVar2 = *(undefined2 *)((char)(pcVar8[0xe] << 1) + 0xb0b);
    puVar7[0x401] = (char)((ushort)uVar2 >> 8);
    puVar7[1] = (char)uVar2;
    pcVar8 = pcVar8 + 0x10;
    uVar2 = *(undefined2 *)((char)(*pcVar9 << 1) + 0xb0b);
    puVar7[0x400] = (char)((ushort)uVar2 >> 8);
    *puVar7 = (char)uVar2;
    DAT_0b2b = DAT_0b2b + -1;
    puVar7 = puVar7 + 0x10;
  } while (DAT_0b2b != '\0');
  return;
}


// f882

void FUN_f882(void)

{
  char cVar1;
  char cVar2;
  char *pcVar3;
  char *pcVar4;
  char *pcVar5;
  char *pcVar6;
  
  pcVar3 = (char *)0x2c00;
  pcVar5 = (char *)0x5cc0;
  DAT_0b03 = ' ';
  do {
    cVar2 = '\x05';
    pcVar4 = pcVar3;
    pcVar6 = pcVar5;
    do {
      cVar1 = *pcVar4;
      if (cVar1 == '\0') {
        cVar1 = -1;
      }
      *pcVar6 = cVar1;
      pcVar6 = pcVar6 + 0x20;
      cVar2 = cVar2 + -1;
      pcVar4 = pcVar4 + 1;
    } while (cVar2 != '\0');
    pcVar3 = pcVar3 + 0x20;
    pcVar5 = pcVar5 + 1;
    DAT_0b03 = DAT_0b03 + -1;
  } while (DAT_0b03 != '\0');
  return;
}


// f8ac

void FUN_f8ac(void)

{
  bool bVar1;
  byte bVar2;
  undefined2 in_D;
  char cVar3;
  byte *pbVar4;
  undefined1 *puVar5;
  undefined1 *puVar6;
  char cStack_1;
  
  bVar2 = (byte)((ushort)in_D >> 8);
  if (bVar2 < 0xc) {
    puVar5 = (undefined1 *)0x5e8c;
    cStack_1 = '\b';
    pbVar4 = (byte *)((char)((bVar2 & 0xf) << 3) + -0x714);
    do {
      bVar2 = *pbVar4;
      cVar3 = '\b';
      do {
        puVar6 = puVar5;
        bVar1 = (bool)(bVar2 & 1);
        bVar2 = bVar2 >> 1;
        if (bVar1) {
          *puVar6 = 0x90;
        }
        else {
          *puVar6 = 0;
        }
        cVar3 = cVar3 + -1;
        puVar5 = puVar6 + 1;
      } while (cVar3 != '\0');
      puVar5 = puVar6 + 0x19;
      cStack_1 = cStack_1 + -1;
      pbVar4 = pbVar4 + 1;
    } while (cStack_1 != '\0');
  }
  return;
}


