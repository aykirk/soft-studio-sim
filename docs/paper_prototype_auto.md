# 自动经济冒烟

```
T1 accept P01
T1 deliver P01 +8
T1 cash=43 rep=1
T2 accept P09
T2 cash=18 rep=1
T3 accept P03
T3 deliver P09 +95
T3 cash=88 rep=2
T4 accept P11
T4 cash=63 rep=2
T5 deliver P03 +36
T5 cash=74 rep=3
T6 accept P05
T6 deliver P11 +72
T6 cash=121 rep=4
T7 accept P02
T7 deliver P05 +80
T7 cash=176 rep=5
T8 accept P04
T8 cash=151 rep=5
T9 deliver P02 +45
T9 deliver P04 +52
T9 cash=223 rep=7
T10 accept P06
T10 cash=198 rep=7
T11 accept P07
T11 cash=173 rep=7
T12 deliver P06 +68
T12 deliver P07 +18
T12 cash=234 rep=9
```

最终现金 **234k**，口碑 **9**。
若长期破产：提高初始现金或降低工资；若过于富裕：降低 pay_amount。
