.global dot_double
.global dot_single
.global map_poly_double
.global map_poly_single
.global sin_x87

.text

dot_double:
    pxor %xmm0, %xmm0  # total = 0.0
    xor %rcx, %rcx   # i = 0
dot_double_loop:
    cmp %rdx, %rcx
    jae dot_double_ret
    movsd (%rdi, %rcx, 8), %xmm1   # xmm1 = arr1[i]
    mulsd (%rsi, %rcx, 8), %xmm1   # xmm1 *= arr2[i]
    addsd %xmm1, %xmm0             # total += xmm1
    inc %rcx
    jmp dot_double_loop
dot_double_ret:
    ret


dot_single:
    pxor %xmm0, %xmm0   # total = 0.0
    xor %rcx, %rcx  # i = 0
dot_single_loop:
    cmp %rdx, %rcx
    jae dot_single_ret
    movss (%rdi, %rcx, 4), %xmm1   # xmm1 = arr1[i]
    mulss (%rsi, %rcx, 4), %xmm1   # xmm1 *= arr2[i]
    addss %xmm1, %xmm0             # total += xmm1
    inc %rcx
    jmp dot_single_loop
dot_single_ret:
    ret


map_poly_double:
    xor %rcx, %rcx    # i = 0
map_poly_double_loop:
    cmp %rdx, %rcx
    jae map_poly_double_ret
    movsd (%rdi, %rcx, 8), %xmm4   # xmm4 = x
    movapd %xmm0, %xmm5   # xmm5 = a
    mulsd %xmm4, %xmm5   # xmm5 = a*x
    addsd %xmm1, %xmm5   # xmm5 = a*x + b
    mulsd %xmm4, %xmm5  # xmm5 = (a*x+b)*x
    addsd %xmm2, %xmm5   # xmm5 = (a*x+b)*x + c
    mulsd %xmm4, %xmm5  # xmm5 = ((a*x+b)*x+c)*x
    addsd %xmm3, %xmm5   # xmm5 = ((a*x+b)*x+c)*x + d
    movsd %xmm5, (%rsi, %rcx, 8)   # output[i] = xmm5
    inc %rcx
    jmp map_poly_double_loop
map_poly_double_ret:
    ret


map_poly_single:
    xor %rcx, %rcx    # i = 0
map_poly_single_loop:
    cmp %rdx, %rcx
    jae map_poly_single_ret
    movss (%rdi, %rcx, 4), %xmm4   # xmm4 = x
    movaps %xmm0, %xmm5   # xmm5 = a
    mulss %xmm4, %xmm5   # xmm5 = a*x
    addss %xmm1, %xmm5  # xmm5 = a*x + b
    mulss %xmm4, %xmm5  # xmm5 = (a*x+b)*x
    addss %xmm2, %xmm5   # xmm5 = (a*x+b)*x + c
    mulss %xmm4, %xmm5   # xmm5 = ((a*x+b)*x+c)*x
    addss %xmm3, %xmm5    # xmm5 = ((a*x+b)*x+c)*x + d
    movss %xmm5, (%rsi, %rcx, 4)   # output[i] = xmm5
    inc %rcx
    jmp map_poly_single_loop
map_poly_single_ret:
    ret


sin_x87:
    mov $0, %rcx
s87_loop:
    cmp %rdx, %rcx
    jae s87_ret
    fldl (%rdi, %rcx, 8)
    fsin
    fstpl (%rsi, %rcx, 8)
    inc %rcx
    jmp s87_loop
s87_ret:
    ret

.section .note.GNU-stack,"",@progbits