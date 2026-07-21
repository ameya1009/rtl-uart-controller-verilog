import os

base_dir = r"C:\Users\ADMIN\.gemini\antigravity\scratch\rtl-uart-controller-verilog"

def write_file(path, content):
    full_path = os.path.join(base_dir, path)
    os.makedirs(os.path.dirname(full_path), exist_ok=True)
    with open(full_path, "w", encoding="utf-8") as f:
        f.write(content.strip() + "\n")
    print(f"Created {full_path}")

interview_q = """
# ASIC / FPGA Interview Preparation (100 Questions)

This document contains 100 meticulously curated interview questions spanning Beginner to Chief Architect levels. These questions represent the rigorous vetting processes at NVIDIA, Apple Silicon, AMD, and Intel.

## Beginner (Q1 - Q20)
1. What is the difference between blocking and non-blocking assignments in Verilog?
2. Why do we use non-blocking assignments (`<=`) in sequential logic?
3. What is a latch, and why is it generally avoided in FPGA/ASIC design?
4. How does a flip-flop differ from a latch?
5. Write the Verilog code for a basic D-Flip-Flop with an active-low synchronous reset.
6. What is the purpose of the start bit in UART?
7. What is the purpose of the stop bit in UART?
8. Explain what baud rate means.
9. How is parity used for error detection?
10. What is a shift register?
11. What is setup time?
12. What is hold time?
13. What happens if setup time is violated?
14. What happens if hold time is violated?
15. What is a clock domain?
16. What does CDC stand for?
17. What is metastability?
18. How do you mitigate metastability when crossing from a slow clock to a fast clock?
19. What is a finite state machine (FSM)?
20. Explain the difference between Mealy and Moore state machines.

## Intermediate (Q21 - Q40)
21. In our UART design, why did we choose a Moore machine over a Mealy machine for the TX logic?
22. How does 16x oversampling improve UART reliability compared to 8x oversampling?
23. Why do we sample exactly at the 8th tick of a 16x oversampler?
24. Explain what a Clock Enable (`CE`) pin is on a standard cell flip-flop.
25. Why is it dangerous to gate a clock using an AND gate in RTL?
26. What is an Integrated Clock Gating (ICG) cell?
27. How do you implement a clock divider cleanly without generating derived clocks?
28. What is the difference between synchronous and asynchronous resets?
29. Why might Apple Silicon or NVIDIA prefer synchronous resets in their massive SoCs?
30. What is reset recovery time?
31. What is reset removal time?
32. Write a SystemVerilog assertion to verify that a state machine transitions from IDLE to START when `tx_start` is high.
33. What is the difference between `$display`, `$monitor`, and `$strobe`?
34. How does a 2-flop synchronizer work mathematically in terms of MTBF (Mean Time Between Failures)?
35. What is the difference between wire and reg in Verilog-2001?
36. What is the equivalent of `reg` in SystemVerilog, and why was it introduced?
37. Explain how synthesis translates an `if-else` tree versus a `case` statement.
38. When would a `case` statement synthesize into a priority encoder?
39. How do you prevent a `case` statement from generating a priority encoder or latches?
40. What does the `parallel_case` synthesis directive do?

## Advanced (Q41 - Q60)
41. If `rx_in` transitions exactly on the setup-time window of the first synchronizer flop, what happens to the output of the second flop?
42. Why is passing a multi-bit bus through a multi-flop synchronizer a catastrophic design flaw?
43. How would you design an asynchronous FIFO to pass multi-bit data between clock domains?
44. Explain the purpose of Gray code in an asynchronous FIFO pointer.
45. In our UART, what happens if the TX baud rate is exactly 3% faster than the RX baud rate? Will 16x oversampling catch the stop bit?
46. Prove mathematically the maximum clock drift percentage tolerable by an 8-bit, 1-stop bit UART using 16x oversampling.
47. How does Design Compiler map an RTL counter into standard cells? What topology (Ripple, Carry-Lookahead, Brent-Kung) is chosen for a 32-bit counter?
48. What is a multicycle path in Static Timing Analysis (STA)?
49. How would you write an SDC constraint (`set_multicycle_path`) for a path that takes 3 clock cycles to compute?
50. What is a false path, and why is it dangerous to overuse `set_false_path` constraints?
51. What is Clock Tree Synthesis (CTS)?
52. How does CTS impact hold time violations?
53. If you have a hold violation after CTS, how does the router fix it?
54. What is OCV (On-Chip Variation) and how does it affect STA?
55. What is the difference between Setup slack and Hold slack?
56. Why are hold checks evaluated on the same clock edge, while setup checks are on the next clock edge?
57. What is the purpose of Formal Verification (e.g., JasperGold)?
58. How does Bounded Model Checking (BMC) differ from dynamic simulation?
59. What is constrained-random verification and why is it central to UVM?
60. Explain the role of a Scoreboard in a UVM testbench.

## Senior Engineer (Q61 - Q80)
61. The backend team reports massive routing congestion around your UART macro. What RTL changes can alleviate this?
62. You notice the UART receiver drops bytes only at 125C (hot corner). What is the likely physical cause?
63. Explain Electromigration (EM). How does the physical design team mitigate it?
64. Explain IR Drop. How does dynamic IR drop affect path timing?
65. Why are high-Vt (HVT) cells used on non-critical paths, and low-Vt (LVT) on critical paths?
66. What is the leakage vs. dynamic power trade-off in modern FinFET nodes (e.g., TSMC 16nm)?
67. How does a scan chain work for DFT (Design for Test)?
68. If the UART RX synchronizer flops are included in the scan chain, what CDC issues could arise during ATPG testing?
69. How do you write RTL to ensure it is scan-friendly?
70. What is the AMBA AXI protocol? How would you wrap this UART IP in an AXI4-Lite slave interface?
71. What is the difference between AXI4 and AXI4-Lite?
72. How would you implement hardware flow control (RTS/CTS) without deadlocking the processor?
73. If the processor cannot service the UART fast enough, causing Overrun errors, how would you redesign the IP?
74. How do you size an asynchronous FIFO? What is the formula?
75. What is a CDC pulse synchronizer? When would you use it instead of a level synchronizer?
76. Explain the concept of "Reconvergence" in CDC. Why is it fatal?
77. How does PrimeTime handle clock uncertainty (`set_clock_uncertainty`)?
78. What is the difference between jitter and skew?
79. How do you close timing on a design that fails by -50ps Setup and -20ps Hold simultaneously on the same path?
80. What is the impact of Double Patterning in 16nm nodes on routing?

## Architect Level (Q81 - Q100)
81. Design an architecture to scale this UART IP to support 64 simultaneous UART channels on a single SoC. How do you optimize area and bus bandwidth?
82. If this UART is placed in an automotive secure enclave (ASIL-D), what redundancy mechanisms (e.g., Lockstep, Parity RAM) must be added?
83. How do you architect a DMA engine attached to the UART to write directly to DDR5 memory without CPU intervention?
84. Describe the system-level impacts of moving this IP from TSMC 16nm to TSMC 3nm (N3E). What RTL assumptions break?
85. In a massive SoC, the UART is 15 millimeters away from the pad ring. The clock takes 2ns to reach the UART. How do you manage this insertion delay?
86. What is the latency cost of traversing a Network-on-Chip (NoC) to reach this UART from a Cortex-A78 core?
87. How would you design a low-power mode where the UART receiver wakes up the entire SoC from Deep Sleep upon detecting a start bit?
88. What are the security implications of exposing a UART console on a production silicon chip?
89. How do you physically disable the UART TX logic post-production using eFuses?
90. Compare the silicon cost, latency, and power of UART vs. I3C vs. SPI for a sensor integration payload of 100 bytes/sec.
91. As a Technical Lead, how do you enforce code quality across a team of 50 RTL engineers working on different IPs?
92. What metrics define a successful tape-out?
93. How do you calculate the Yield of an ASIC given its defect density and die area?
94. If the yield is catastrophically low due to the pad ring surrounding the UART, how do you debug it post-silicon?
95. What is the role of an FPGA prototype (e.g., Palladium/Protium) in verifying a 100-million gate SoC before tape-out?
96. How do you map a purely ASIC-optimized clock tree (with ICGs) into a Xilinx UltraScale+ FPGA for prototyping?
97. What is the difference between RTL simulation, Gate-level simulation (GLS), and GLS with SDF annotation?
98. Why do we still run GLS if Static Timing Analysis (STA) guarantees timing?
99. Explain the 'Shift-Left' paradigm in semiconductor engineering.
100. If you were to start a fabless semiconductor company tomorrow, what is the exact flow from specification to GDSII that your engineering team would follow?
"""

write_file("docs/Interview_Preparation.md", interview_q)
print("Done part 3")
