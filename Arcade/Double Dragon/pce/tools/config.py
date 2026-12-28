"""Port configuration: what is replaced by hand written code, entries, I/O mapping."""
native = [        # name, bank, first address, end
    ("boot", None, 0x8000, 0x8048), ("irq", None, 0x8056, 0x80BA), ("coin", None, 0x897C, 0x8A7F), ("selftest", None, 0xB813, 0xB9B0), ("subwait", None, 0x8A8C, 0x8A9D),
    ("vwait", None, 0xB793, 0xB7A3), ("drawmap", None, 0xE5BD, 0xE79A), ("bgaddr", None, 0xE828, 0xE868), ("scrollregs", None, 0xE90B, 0xE94F), ("palettes", None, 0xEE30, 0xEED5), ("palettes", None, 0xE9CE, 0xEA14),
    ("drawlist", 1, 0x411E, 0x420B), ("clears", 0, 0x41BF, 0x41F0), ("spr", 0, 0x41F0, 0x4242), ("flip", 0, 0x42B4, 0x42D3), ("soundplay", 0, 0x44CD, 0x44DC),
    ("title", 0, 0x4A97, 0x4AB7), ("title", 0, 0x4AC7, 0x4B7A), ("credits", 3, 0x7620, 0x76C0),
]
# native routines: K = in the kernel page (plain jsr), N = in the segment of the hand written code (far call)
where = {"mem_clear": "K", "clear_zp_tail": "N", "clear_bg_vram": "N", "clear_fg_vram": "N", "sprites_hide_rest": "K", "clear_sprites": "N", "flip_screen_set": "K",
         "sound_play": "K", "draw_list_send": "N", "sub_cpu_halt_wait": "K", "wait_vblank": "K", "wait_vblank_end": "K", "draw_columns": "K",
         "draw_rows": "K", "scroll_regs_write": "N", "scroll_regs_request": "N", "palette_sets_init": "N", "palette_sets_load": "N", "bg_vram_address": "K", "title_bg_blank": "N", "bg_palette_change": "N",
         "scroll_home": "K", "title_bg_draw": "N", "title_sprites_draw": "K", "title_letters_draw": "N", "credits_scroll_write": "N", "credits_clear": "N", "credits_draw_row": "K"}
native_uses = {}
native_defs = {}
entries = ["8048", "80BA", "8144"]        # start after the boot code; title page and start page (entered by the kernel when a key is pressed in attract mode)
noreturn = set()
ret_live = {}
jump_tables = {"A905": (None, []), "B004": (None, ["AF16", "AF22", "AF4C", "B017", "B039"]), "b4:4361": (None, ["b4:4363", "b4:4406", "b4:442F", "b4:4470"]),
               "b4:452B": (None, ["b4:4546", "b4:45AC"])}
# four tables (one per mission) one after the other: the prefix turns address + index into one index
AREA_TRIG = (0x508A, 34)
neutral = {(3, 0x6DEF), (3, 0x6DFC)}
nested = {"enemy_attack_ptrs": ("A908", 11), "exit_m2_ptrs": ("B007", 2)}      # tables of tables of code addresses, emitted into the segment of the jump
custom = {
    "836A": ["ldx #$FF", "txs"],                                                  # play_start: top level, start with an empty stack
    "b4:41A1": ["plx"] * 4 + ["rts"], "b4:41A3": [], "b4:41A4": [], "b4:41A6": [],      # leaves two callers
    "b4:45CF": ["bra *"], "b4:45D1": [], "b4:45D3": [], "b4:45D6": [], "b4:45D9": [], "b4:45DC": [], "b4:45E1": [],
    # routine from the item table ($453B): kind 1 or 4; its box table stays data
    "b4:452B": ["lda (rX)", "cmp #1", "bne @x", "jsr @b4:4546", "bra @y", "@x:", "jsr @b4:45AC", "@y:"],
    # tables of tables: rY points to a table of code addresses in the code segment
    "A8F8": [], "A8FC": ["tax", "lda enemy_attack_ptrs,x", "sta rY", "lda enemy_attack_ptrs+1,x", "sta rY+1"],
    "A905": ["tay", "lda (rY),y", "sta rJ", "iny", "lda (rY),y", "sta rJ+1", "jmp (rJ+$2000)"],
    "AFF7": [], "AFFB": ["tax", "lda exit_m2_ptrs,x", "sta rY", "lda exit_m2_ptrs+1,x", "sta rY+1"],
    "B004": ["tay", "lda (rY),y", "sta rJ", "iny", "lda (rY),y", "sta rJ+1", "jmp (rJ+$2000)"],
    # tiles of events: address = packed world position from the native bg_vram_address
    "b0:53FE": ["jsr bg_putX"], "b0:56DF": ["jsr bg_putY"], "b0:5BE2": ["jsr bg_putY"], "b4:7E91": ["jsr bg_putY"],
}
custom["b0:445E"] = ["ldx cur_player", "lda joy,x", "rts"]         # buttons, already in the format of the game
custom["b0:5087"] = ["lda rX", "sec", "sbc #<area_trig_tbl_m0", "clc", "adc rB", "sta rB"]
# no item list exists for mission 3 (the arcade reads a wild pointer, address FFFF or 0004): use an empty one
custom["b0:78BA"] = ["ldx rB", "lda spawn_mission", "cmp #3", "bcc @x", "ldx #<items_m0_0", "stx rY", "ldx #>items_m0_0", "stx rY+1", "bra @y", "@x:",
                     "sxy", "lda (rY),y", "tax", "iny", "lda (rY),y", "stx rY+1", "sta rY", "@y:"]
# after the last boss spawn_mission is 4: behind the table the arcade gets the address $2030 (shared RAM) and finds an end mark there
custom["b0:610C"] = ["lda rY+1", "cmp #$40", "bcs @x", "lda #$FF", "bra @y", "@x:", "lda (rY)", "@y:"]
# original bug: end_npc_leave (b3:73A6) returns with X = $2000 instead of the figure once; the arcade then reads $FF from the shared RAM (pose "invisible")
custom["b3:7285"] = ["lda rX+1", "cmp #$20", "bcc @x", "rts", "@x:", "lda #$1F"]
# a hit set of $FFFF (none) reads the priority from address $FFFF: 0 on the arcade
custom["b0:6ADD"] = ["cla", "ldx rX+1", "inx", "beq @x", "lda (rX)", "@x:"]
custom["b0:6ADF"] = ["ldx rY+1", "inx", "bne @x", "cmp #0", "bra @y", "@x:", "cmp (rY)", "@y:"]
prefix = {"836A": True, "b0:5087": True}           # custom text goes in front of the translated instruction
io = {"IO_BANKSWITCH": "jsr setbank", "IO_SOUNDLATCH": "jsr snd_cmd", "IO_NMI_ACK": "jsr frame_sync", "IO_IRQ_ACK": None, "IO_FIRQ_ACK": None, "IO_SUB_NMI": None,
      "IO_SCROLLX_LO": None, "IO_SCROLLY_LO": None, "IO_P1": "io_p1", "IO_P2": "io_p2", "IO_EXTRA": "io_extra", "IO_DSW0": "io_dsw0", "IO_DSW1": "io_dsw1"}
# fixed ROM data nobody reads any more (first, end)
drop_data = [(0x8000, 0x80BA), (0x897C, 0x8A9D), (0xB7A3, 0xB7A8), (0xB813, 0xB9B0), (0xE06C, 0xE080), (0xE868, 0xE872), (0xEC24, 0xECE6), (0xEED5, 0xF900), (0xFE00, 0x10000)]
together = [["b4:41A1", "b4:4361", "b4:452B", "b4:4363", "b4:4406", "b4:442F", "b4:4470"]]      # collision code that drops return addresses must not be split
