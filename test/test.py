# Cocotb chỉ chờ kết quả từ testbench Verilog; không chứa kịch bản UART.
import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def test_verilog_integration(dut):
    for _ in range(200):
        await Timer(1, unit="us")
        if int(dut.tb_complete.value) == 1:
            assert int(dut.tb_errors.value) == 0, "Verilog integration test failed"
            return
    assert False, "Verilog integration test timeout (200 us)"
