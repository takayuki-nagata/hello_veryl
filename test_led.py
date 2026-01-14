import cocotb
from cocotb.triggers import ClockCycles, RisingEdge, Timer
from cocotb.clock import Clock

CLK_PERIOD_NS = 37 # 27MHz
RESET_CYCLES = 5
WAIT_TIME = 14 * CLK_PERIOD_NS + CLK_PERIOD_NS // 2
EXPECTED_VALUE = 0xf

@cocotb.test()
async def test_hello_veryl_led(dut):
    """Test the LED counter logic."""
    clock = Clock(dut.clk, CLK_PERIOD_NS, unit="ns")
    cocotb.start_soon(clock.start())

    dut.rst_i.value = 1 # Pull UP

    cocotb.log.info("Resetting...")
    dut.rst_i.value = 0
    await ClockCycles(dut.clk, RESET_CYCLES)
    dut.rst_i.value = 1

    cocotb.log.info("Waiting for first clock edge")
    await RisingEdge(dut.clk)

    cocotb.log.info(f"Waiting for {WAIT_TIME} ns")
    await Timer(WAIT_TIME, unit="ns")
    
    assert dut.counter.value == EXPECTED_VALUE, f"Expected {EXPECTED_VALUE}, got {dut.counter.value}"