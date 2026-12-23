#include "sbst.inc"

/* Same compaction as SBST_SIG, but reg is rs1: it is read on port 1. */
.macro SIG_PORT1 reg
    slli t5, a0, 1
    srli t6, a0, 31
    or   a0, t5, t6
    xor  a0, \reg, a0
.endm

/* Reads every register under test on both ports. */
.macro READ_ALL
    .irp r, t0, t1, t2, t3, t4, a1, a2, a3, a4, a5, a6, a7          
    SIG_PORT1 \r
    SBST_SIG  \r                /* xor a0, a0, reg: reg is rs2, port 2 */
    .endr
.endm

SBST_BEGIN
    SBST_SIG_INIT
    /* Pass 1: write all, then read all. */
    li   t0, 0x5a5                  /* x5 = 00101: even parity  */
    li   t1, 0x5a5                  /* x6 = 00110: even parity  */
    li   t2, ~0x5a5                 /* x7 = 00111: odd parity   */
    li   t3, ~0x5a5                 /* x28 = 11100: odd parity  */
    li   t4, 0x5a5                  /* x29 = 11101: even parity */
    li   a1, ~0x5a5                 /* x11 = 01011: odd parity  */
    li   a2, 0x5a5                  /* x12 = 01100: even parity */
    li   a3, ~0x5a5                 /* x13 = 01101: odd parity  */
    li   a4, ~0x5a5                 /* x14 = 01110: odd parity  */
    li   a5, 0x5a5                  /* x15 = 01111: even parity */
    li   a6, ~0x5a5                 /* x16 = 10000: odd parity  */
    li   a7, 0x5a5                  /* x17 = 10001: even parity */
    
    READ_ALL

    /* Pass 2: the complements. */
    /* The parity is the opposite and so the value for each register */

    li   t0, ~0x5a5
    li   t1, ~0x5a5
    li   t2, 0x5a5
    li   t3, 0x5a5    
    li   t4, ~0x5a5    
    li   a1, 0x5a5    
    li   a2, ~0x5a5    
    li   a3, 0x5a5    
    li   a4, 0x5a5    
    li   a5, ~0x5a5    
    li   a6, 0x5a5    
    li   a7, ~0x5a5

    READ_ALL
    ret
SBST_END
