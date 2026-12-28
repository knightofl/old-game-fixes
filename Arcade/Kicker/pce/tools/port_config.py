"""What is replaced by hand written code, where things go, and which code draws into the tile map."""
code_data = {}
rename = {}
# label or description: (first address, end address)
native = {
    "boot": (0x6000, 0x61A9), "fill_unused": (0x61FF, 0x620D), "irq": (0x620D, 0x626B),
    "flip": (0x634C, 0x635E), "unused1": (0x641C, 0x642B),
    "edge": (0x69AE, 0x6A3C), "swap": (0x6E49, 0x6E7B), "digits": (0x7168, 0x7207), "stage": (0x7268, 0x72E1),
    "rankstep": (0x73CF, 0x7416), "spriteflip": (0x8F92, 0x8FA0),
    "nmi": (0xA75C, 0xA765), "sndrts": (0xA7DF, 0xA7E9),
    "tests": (0xB453, 0xBA3B),
}
# the 6809 I/O addresses: None = the store is dropped
io = {"IO_CTRL": None, "IO_WATCHDOG": None, "IO_SCROLL": None, "IO_PALBANK": "pal_bank",
      "IO_SYSTEM": "pad_system", "IO_P1": "pad_p1", "IO_P2": "pad_p2"}
# sound chip stores become calls of the register layer in psg.s; strobes are not needed
call_store = {"IO_SN1_DATA": "sn1_write", "IO_SN2_DATA": "sn2_write"}
io.update(IO_SN1_STROBE=None, IO_SN2_STROBE=None)
extra_labels = {0xA765: "nmi_body", 0x6335: "attract_code"}
# the arcade program sometimes follows a null script pointer or reads the empty address $000F and gets zeros; here that
# is the I/O page, so these reads go to constants instead
io["$000F"] = "zero_byte"
inject = {0x669B: "jsr anim_null1", 0x6631: "jsr anim_null2", 0x665C: "jsr anim_null4", 0xABE9: "jsr pitch_null",
          0x61C3: "jsr task_arg_again"}      # LDD of a queue entry is not atomic here: the interrupt may fill it halfway
vram_code = [(0x61CA, 0x61FF), (0x642B, 0x6454), (0x66B3, 0x66CB), (0x6B83, 0x6B9C), (0x6CD4, 0x6D90), (0x6EAE, 0x6EDC), (0x6F4B, 0x6FB4),
             (0x70CC, 0x70D6), (0x7207, 0x7268), (0x72E1, 0x7345), (0x7381, 0x73CF), (0x7721, 0x7745), (0x7B7E, 0x7BBF),
             (0xA560, 0xA579), (0xA5E8, 0xA60F)]
def vram_regs(a):
    if 0x6CD4 <= a < 0x6D90: return "U"
    if 0x6B83 <= a < 0x6B9C or 0x7721 <= a < 0x7745 or 0x7B7E <= a < 0x7BBF: return "Y"
    return "X"
def segment(i):
    a = i.addr
    if 0xA6E1 <= a < 0xAE60 or 0xA6D0 <= a < 0xA6E1: return "Csound"
    if i.file == "sound": return "Creq"
    return "C" + i.file
def data_segment(f, a):
    if f == "data_stage_maps": return "maps"
    if f == "sound": return "sound" if a < 0xAE60 else "main"
    if f == "data_sound": return "sound" if a < 0xF7F4 else "main"
    if f == "data_misc" and a >= 0xF8E5: return None      # test mode texts, checksums, vectors
    return "main"

# texts that only make sense on an arcade machine: label -> (new video address or None, new text)
text = {"msg_deposit_coin": ("vram_3EF1-$40", "PUSH@RUN@BUTTON?"),
        "msg_copyright": ("vram_3EDD-1", ":@KONAMI@1985?")}      # one row higher: the lowest rows are cut
