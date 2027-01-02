; Z80 레지스터 자리. 번호 0 = 보통 묶음, 1 = 보조 묶음(원본의 exx 쪽).
.globalzp zA2, zR, zXP, zIX, zIY
.globalzp zC0, zB0, zE0, zD0, zL0, zH0, zC1, zB1, zE1, zD1, zL1, zH1
.define zBC0 zC0
.define zDE0 zE0
.define zHL0 zL0
.define zBC1 zC1
.define zDE1 zE1
.define zHL1 zL1
.global n_ldir0, n_ldir1
.globalzp zFar
.global far_call, r_reg, rnd_xor, sound_request, sound_request_filtered, gate_warp_by_index, vdp_copy_rect_wrap_dy, vdp_copy_rect_wrap_sy
.global vdp_copy_logical_wrap_dy, vdp_fill_rect_wrap_dy, screen_disable, palette_set, palette_load_list
.global vdp_copy_rect_wrap_dy_x, vdp_copy_rect_wrap_sy_x, vdp_copy_logical_wrap_dy_x, vdp_fill_rect_wrap_dy_x
