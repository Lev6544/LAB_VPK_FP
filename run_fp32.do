# Run from the LAB_FP_VPK project directory.
onerror {quit -f -code 1}
onbreak {quit -f -code 1}

if {![file isdirectory work]} {
    vlib work
}

vlog -sv -timescale {1 ns / 1 ps} -work work -f rtl.f sim/tb_fp32_top.sv
vsim -t 1ps -voptargs=+acc work.tb_fp32_top
run -all

if {[string trim [examine -radix binary sim:/tb_fp32_top/test_passed]] ne "1"} {
    puts stderr "FAIL: tb_fp32_top did not report success"
    quit -f -code 1
}
quit -f -code 0
